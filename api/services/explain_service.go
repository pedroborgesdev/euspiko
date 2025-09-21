package services

import (
	"context"
	"euspiko/client"
	"euspiko/config"
	"euspiko/logger"
	"euspiko/models"
	"euspiko/utils"
	"fmt"
	"regexp"
	"strings"
	"time"

	"google.golang.org/genai"
)

type ExplainService struct {
	client *client.Client
}

func NewExplainService() *ExplainService {
	return &ExplainService{
		client: client.NewClient(config.AppConfig.CLIENT_KEY),
	}
}

func (s *ExplainService) Explain(req *utils.TranslateRequest) (*models.Explained, error) {
	text := s.mountRequest(req.Text, req.Language, req.Model)

	ctx, cancel := context.WithTimeout(s.client.Ctx, 15*time.Second)
	defer cancel()

	var result *genai.GenerateContentResponse
	var err error
	backoff := time.Second
	maxRetries := 5

	for attempt := 1; attempt <= maxRetries; attempt++ {
		if ctx.Err() == context.DeadlineExceeded {
			return nil, fmt.Errorf("server is overloaded, retry later")
		}

		result, err = s.client.Models().GenerateContent(
			ctx,
			"gemini-2.5-flash-lite",
			genai.Text(text),
			nil,
		)

		if err == nil {
			break
		}

		logger.Log("WARN", fmt.Sprintf("API request failed (attempt %d/%d)", attempt, maxRetries),
			[]logger.LogDetail{
				{Key: "reason", Value: err.Error()},
			},
			true,
		)

		if strings.Contains(err.Error(), "503") || strings.Contains(err.Error(), "429") {
			time.Sleep(backoff)
			backoff *= 5
			continue
		}

		return nil, err
	}

	if err != nil {
		return nil, fmt.Errorf("server is overloaded, retry later")
	}

	print(result.Text())
	to_parse := result.Text()
	formated_result, err := s.parseResult(to_parse, req.Model)
	if err != nil {
		logger.Log("ERROR", "failed to parse result", []logger.LogDetail{
			{Key: "reason", Value: err.Error()},
		}, true)
		return nil, err
	}

	return formated_result, nil
}

func (s *ExplainService) mountRequest(text string, lang string, model string) string {
	return fmt.Sprintf(`
		Explique a frase: "%s"
		Traduza e explique para o idioma: %s

		RESPONDA APENAS COM UM OBJETO JSON VÁLIDO no formato abaixo:

		{
		"translate": "Tradução completa e natural da frase",
		"explain": "Explicação curta e objetiva do significado da frase (sempre em %s)",
		"expressions": {
			"LOL": "Explicação breve do uso dessa expressão no contexto da frase",
			"btw": "Explicação breve do uso dessa expressão no contexto da frase"
		}
		}

		Regras obrigatórias:
		1. A resposta deve ser JSON puro — **sem** texto adicional, sem markdown, sem comentários e sem campos extras.
		2. "translate": somente a tradução da frase; não acrescente notas ou explicações.
		3. "explain": 1–3 frases, direta e sempre no idioma indicado (veja acima).
		4. "expressions": inclua apenas expressões/termos relevantes encontrados na frase; cada valor é uma explicação curta do uso naquele contexto. Se não houver, retorne {}.
		5. Priorize o contexto para escolher sentido e tom; evite traduções literais que alterem o sentido.
		6. JSON deve ser válido (sem vírgula final em objetos, chaves com caixa exata, etc.).
	`, text, lang, lang)
}

func (s *ExplainService) parseResult(text string, model string) (*models.Explained, error) {
	translated := &models.Explained{}

	text = strings.TrimSpace(text)

	if strings.Contains(text, "ERROR=") {
		reErr := regexp.MustCompile(`ERROR=(.*)`)
		if match := reErr.FindStringSubmatch(text); len(match) > 1 {
			return nil, fmt.Errorf("%s", strings.TrimSpace(match[1]))
		}
		return nil, fmt.Errorf("unknown error response")
	}

	re := regexp.MustCompile(`(?m)^\d=(.*)`)
	matches := re.FindAllStringSubmatch(text, -1)

	if len(matches) != 1 {
		return nil, fmt.Errorf("failed to parse response")
	}

	translated.Explain = extractExplain(matches[0][1])

	return translated, nil
}

func extractExplain(block string) string {
	block = strings.TrimSpace(block)

	if strings.HasPrefix(block, "&[") && strings.HasSuffix(block, "]&") {
		return block[2 : len(block)-2]
	} else if strings.HasPrefix(block, "&") && strings.HasSuffix(block, "&") {
		return block[1 : len(block)-1]
	} else if strings.HasPrefix(block, "[") && strings.HasSuffix(block, "]") {
		return block[1 : len(block)-1]
	}

	return block
}

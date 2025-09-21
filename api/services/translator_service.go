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

type TranslateService struct {
	client *client.Client
}

func NewTranslateService() *TranslateService {
	return &TranslateService{
		client: client.NewClient(config.AppConfig.CLIENT_KEY),
	}
}

func (s *TranslateService) Translate(req *utils.TranslateRequest) (*models.Translated, error) {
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

func (s *TranslateService) mountRequest(text string, lang string, model string) string {
	var pattern string

	if model == "" {
		pattern = fmt.Sprintf(`
			Traduza a frase: '%s'
			para o idioma **%s**, como um nativo falaria.
			Forneça 4 variações: 1=formal, 2=informal, 3=gíria/das ruas, 4=com leves abreviações e expressões da internet (ex: LOL (use as expressoes de acordo com a lingua)).
			Retorne apenas no seguinte formato (n=transalation), sem explicações extras: 1=tradução\nformal\n2=tradução informal\n3=tradução gíria\n4=tradução internet

			Regras:
				1. Filtre palavroes e palavras pejorativas utilizando * (asteriscos).
				2. Se considerar a frase criminosa (expliciatamente), retorne apenas ERROR=recused
		`, text, lang)
	} else {
		pattern = fmt.Sprintf(`
			Traduza a frase: '%s'
			para o idioma **%s**, como um nativo falaria.
			Forneça 1 variações: 1=%s
			Retorne apenas n  ]o seguinte formato (n=transalation), sem explicações extras: 1=%s

			Regras: Se voce considerar a frase que deve ser traduzida com tons sexuais ou criminosos (exceto palavroes), retorne apenas ERROR=recused
		`, text, lang, model, model)
	}

	return pattern
}

func (s *TranslateService) parseResult(text string, model string) (*models.Translated, error) {
	translated := &models.Translated{}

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

	if model == "" {
		if len(matches) != 4 {
			return nil, fmt.Errorf("failed to parse response")
		}

		translated.Formal = extractTranslation(matches[0][1])
		translated.Informal = extractTranslation(matches[1][1])
		translated.Street = extractTranslation(matches[2][1])
		translated.Internet = extractTranslation(matches[3][1])
	} else {
		if len(matches) != 1 {
			return nil, fmt.Errorf("failed to parse response")
		}

		translated.Any = extractTranslation(matches[0][1])
	}

	return translated, nil
}

func extractTranslation(block string) string {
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

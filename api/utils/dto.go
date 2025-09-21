package utils

type TranslateRequest struct {
	Text     string `json:"text" binding:"required"`
	Language string `json:"language" binding:"required"`
	Model    string `json:"model"`
}

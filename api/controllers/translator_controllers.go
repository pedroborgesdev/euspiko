package controllers

import (
	"euspiko/logger"
	"euspiko/services"
	"euspiko/utils"

	"github.com/gin-gonic/gin"
)

type TranslateController struct {
	translateService *services.TranslateService
}

func NewTranslateController() *TranslateController {
	return &TranslateController{
		translateService: services.NewTranslateService(),
	}
}

func (c *TranslateController) Translate(ctx *gin.Context) {
	var req *utils.TranslateRequest
	if err := ctx.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(ctx, gin.H{"error": err.Error()})
		return
	}

	translated, err := c.translateService.Translate(req)
	if err != nil {
		utils.InternalError(ctx, gin.H{"error": err.Error()})
		logger.Log("ERROR", "failed to translate", []logger.LogDetail{
			{Key: "reason", Value: err.Error()},
		}, true)
		return
	}

	response := make(map[string]string)

	if translated.Formal != "" {
		response["formal"] = translated.Formal
	}
	if translated.Informal != "" {
		response["informal"] = translated.Informal
	}
	if translated.Street != "" {
		response["street"] = translated.Street
	}
	if translated.Internet != "" {
		response["internet"] = translated.Internet
	}
	if translated.Any != "" {
		response["any"] = translated.Any
	}

	utils.Success(ctx, gin.H{
		"translated": response,
	})
}

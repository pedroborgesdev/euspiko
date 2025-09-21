package controllers

import (
	"euspiko/logger"
	"euspiko/services"
	"euspiko/utils"

	"github.com/gin-gonic/gin"
)

type ExplainController struct {
	explainService *services.ExplainService
}

func NewExplainController() *ExplainController {
	return &ExplainController{
		explainService: services.NewExplainService(),
	}
}

func (c *ExplainController) Explain(ctx *gin.Context) {
	var req *utils.TranslateRequest
	if err := ctx.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(ctx, gin.H{"error": err.Error()})
		return
	}

	explained, err := c.explainService.Explain(req)
	if err != nil {
		utils.InternalError(ctx, gin.H{"error": err.Error()})
		logger.Log("ERROR", "failed to translate", []logger.LogDetail{
			{Key: "reason", Value: err.Error()},
		}, true)
		return
	}

	response := make(map[string]string)

	if explained.Explain != "" {
		response["explain"] = explained.Explain
	}

	utils.Success(ctx, gin.H{
		"translated": response,
	})
}

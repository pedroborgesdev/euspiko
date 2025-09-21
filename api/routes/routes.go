package routes

import (
	"euspiko/controllers"

	"github.com/gin-gonic/gin"
)

func SetupRoutes(router *gin.Engine) {
	translateController := controllers.NewTranslateController()
	explainController := controllers.NewExplainController()

	router.POST("/translate", translateController.Translate)
	router.POST("/explain", explainController.Explain)
}


PORT=8086

.PHONY: kill run restart

kill:
	@echo "🔪 Killing process on port $(PORT)..."
	@sudo lsof -ti:$(PORT) | xargs -r sudo kill -9 || true

run:
	@echo "🚀 Starting Lapis server (development)..."
	lapis server development

restart: kill run

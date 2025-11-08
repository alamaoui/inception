GREEN = \033[0;32m
YELLOW = \033[0;33m
RED = \033[0;31m
BLUE = \033[0;34m
NC = \033[0m # No Color

DATA_DIR = /home/${USER}/data
MARIADB_DIR = $(DATA_DIR)/mariadb
WORDPRESS_DIR = $(DATA_DIR)/wordpress
COMPOSE_FILE = srcs/docker-compose.yml

all: setup up

setup:
	@if [ ! -d "$(DATA_DIR)" ]; then \
		echo "$(YELLOW)Creating $(DATA_DIR)...$(NC)"; \
		sudo mkdir -p $(MARIADB_DIR) $(WORDPRESS_DIR); \
		sudo chown -R $(USER):$(USER) $(DATA_DIR); \
		sudo chmod -R 755 $(DATA_DIR); \
		echo "$(GREEN) Data directories created$(NC)"; \
	else \
		echo "$(GREEN) Data directories already exist$(NC)"; \
	fi

up: setup
	@docker compose -f $(COMPOSE_FILE) up -d --build

down:
	@docker compose -f $(COMPOSE_FILE) down
	@echo "$(GREEN) Containers stopped$(NC)"

stop:
	@docker compose -f $(COMPOSE_FILE) stop
	@echo "$(GREEN) Containers stopped$(NC)"

start:
	@docker compose -f $(COMPOSE_FILE) start
	@echo "$(GREEN) Containers started$(NC)"

restart:
	@docker compose -f $(COMPOSE_FILE) restart
	@echo "$(GREEN) Containers restarted$(NC)"

clean: down
	@docker compose -f $(COMPOSE_FILE) down --volumes --remove-orphans
	@echo "$(GREEN) Cleanup complete - Your local data is preserved$(NC)"

fclean: clean
	@sudo rm -rf $(DATA_DIR)
	@docker rmi -f $$(docker images -qa ) 2>/dev/null || true
	@echo "$(GREEN) Full cleanup complete$(NC)"

re: fclean all


logs:
	@docker compose -f $(COMPOSE_FILE) logs -f

ps:
	@docker compose -f $(COMPOSE_FILE) ps

.PHONY: all setup up down stop start restart clean fclean re logs ps

# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: nmeintje <nmeintje@student.hive.fi>        +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2025/08/20 11:59:37 by nmeintje          #+#    #+#              #
#    Updated: 2025/08/20 12:02:12 by nmeintje         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

# colours
DEFAULT := \033[0;0m
YELLOW := \033[33m
RED := \033[31m
BLUE := \033[1;34m
GREEN := \033[1;32m
CYAN := \033[1;36m
MAGENTA := \033[1;35m

# config
DOCKER_COMPOSE_FILE :=./srcs/docker-compose.yml
DATA_DIR := $(HOME)/data
DB_DIR := $(DATA_DIR)/mdb_data
WP_DIR := $(DATA_DIR)/wp_data

# docker compose detection
ifeq (, $(shell which docker-compose 2>/dev/null))
	DOCKER_COMPOSE := docker compose -f $(DOCKER_COMPOSE_FILE) --env-file ./srcs/.env
else
	DOCKER_COMPOSE := docker-compose -f $(DOCKER_COMPOSE_FILE) --env-file ./srcs/.env
endif

# so each rule is not echo'd
.SILENT:

# targets
all: up

# checks that docker and compose are installed
check:
	command -v docker >/dev/null 2>&1 || { echo "$(RED)Error: Docker is not installed.$(DEFAULT)"; exit 1; }
	$(DOCKER_COMPOSE) version >/dev/null 2>&1 || { echo "$(RED)Error: Docker compose is not installed.$(DEFAULT)"; exit 1; }

# build and start containers
up: check build_dirs
	echo -e "$(CYAN)Building containers...$(DEFAULT)"
	$(DOCKER_COMPOSE) up --build -d
	echo -e "$(BLUE)All services are up and running.$(DEFAULT)"

# create local directories
build_dirs:
	echo -e "$(GREEN)Creating data volumes...$(DEFAULT)"
	mkdir -p $(DB_DIR) $(WP_DIR)

# stopping containers
down:
	echo -e "$(RED)Stopping containers...$(DEFAULT)"
	$(DOCKER_COMPOSE) down

# container status
ps:
	echo -e "$(YELLOW)Listing container status...$(DEFAULT)"
	$(DOCKER_COMPOSE) ps

# logs
logs:
	echo -e "$(YELLOW)Streaming container logs...$(DEFAULT)"
	echo -e "$(YELLOW)Press"
	-$(DOCKER_COMPOSE) logs -f

# remove containers and data directories
clean: down
	echo -e "$(MAGENTA)Removing data directories in $(DATA_DIR)...$(DEFAULT)"
	if [ -d $(DATA_DIR) ]; then \
		sudo rm -rf $(DATA_DIR); \
		echo -e "$(BLUE)Removed $(DATA_DIR)$(DEFAULT)"; \
	else \
		echo -e "$(RED)$(DATA_DIR) does not exist. Skipping removal.$(DEFAULT)"; \
	fi

# remove containers, volumes, images and networks
fclean: clean
	echo -e "$(MAGENTA)Removing all Docker data and local volumes...$(DEFAULT)"
	$(DOCKER_COMPOSE) down -v --rmi all
	echo -e "$(BLUE)All Docker images, volumes and networks have been removed.$(DEFAULT)"

# rebuild everything
re: fclean all

# show help
help:
	echo "Available targets:"
	echo "	all, up		Build and start containers"
	echo "	down		Stop containers"
	echo "	ps		Show container status"
	echo "	logs		Show container logs"
	echo "	clean		Stop containers and remove data directories"
	echo "	fclean		Remove all Docker data and volumes"
	echo "	re		Remove everything"
	echo "	help		Show this help message"

.PHONY: all up down build_dirs clean fclean re help

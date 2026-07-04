# Ajusta las cinco recetas al proyecto. Cada una debe devolver el estado del comando.
CMD_SETUP = <comando-setup>
CMD_DEV = <comando-dev>
CMD_TEST = <comando-test>
CMD_LINT = <comando-lint>
CMD_FMT = <comando-fmt>

# Un marcador o una receta vacía deben dar un error antes de llegar al intérprete.
run = $(if $(filter-out <comando-%>,$(strip $($(1)))),$($(1)),$(error Define $(1) en el Makefile para ejecutar make $@))

.PHONY: help setup dev test lint fmt check

help:
	@printf '%s\n' 'make setup  Prepara las dependencias' \
	  'make dev    Arranca el proyecto en local' \
	  'make test   Ejecuta las pruebas' \
	  'make lint   Comprueba el código' \
	  'make fmt    Aplica el formato' \
	  'make check  Ejecuta lint y test' \
	  'make help   Muestra esta ayuda'

setup:
	@$(call run,CMD_SETUP)

dev:
	@$(call run,CMD_DEV)

test:
	@$(call run,CMD_TEST)

lint:
	@$(call run,CMD_LINT)

fmt:
	@$(call run,CMD_FMT)

check: lint test

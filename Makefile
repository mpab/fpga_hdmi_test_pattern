#!/usr/bin/make -f
MAKE_SELF := $(notdir $(MAKE)) -f $(lastword $(MAKEFILE_LIST))
################################################################################
# FPGA application makefile
# Author: mpab
# Copyright (c) 2026-, mpab
# All rights reserved.
#
################################################################################
env_mk := $(realpath $(dir $(lastword $(MAKEFILE_LIST))))/.env/env.mk
include $(env_mk)

ALL_DIRS := . $(wildcard */.)
PROJ_DIRS := verilator vivado vitis mister
TEST_DIRS := $(wildcard ./tests/*/)
ACTION_DIRS := $(PROJ_DIRS) $(TEST_DIRS)
PROJECTS := verilator xilinx mister

########################################################################
############################# Targets ##################################
########################################################################

##@ Targets

.PHONY: $(PROJECTS)
all: $(PROJECTS) ## build all $(PROJECTS)

.PHONY: show_vars
show_vars: ## show $PROJ_DIRS, $PROJECTS, $ACTION_DIRS, $TEST_DIRS
	@echo "PROJ_DIRS ${PROJ_DIRS}"
	@echo "PROJECTS ${PROJECTS}"
	@echo "ACTION_DIRS ${ACTION_DIRS}"
	@echo "TEST_DIRS ${TEST_DIRS}"

.PHONY: verilator
verilator: ## build verilator simulation target
	$(MAKE) -f verilator/Makefile

.PHONY: xilinx
xilinx: ## build xilinx targets (vivado, then vitis)
	$(MAKE) -f xilinx.mk

.PHONY: mister
mister: ## build mister target
	$(MAKE) -f mister/Makefile

.PHONY: tests
tests: ## build tests targets
	for dir in $(TEST_DIRS); do \
	    $(MAKE) -C $$dir; \
	done

tidy: ## delete all none-build artifacts (log files, etc.) in $(ALL_DIRS)
	@for dir in $(ALL_DIRS); do \
		echo tidy $$dir ; \
		rm -rf $$dir/__pycache__ ; \
		rm -rf $$dir/*.log ; \
		rm -rf $$dir/*.jou ; \
		rm -rf $$dir/.Xil ; \
		rm -rf $$dir/NA ; \
		rm -rf $$dir/dfx_runtime.txt ; \
		rm -rf $$dir/*.str ; \
	done

clean: ## clean $(ACTION_DIRS)
	@for dir in $(ACTION_DIRS); do \
		$(MAKE) -C $$dir clean; \
	done

distclean: tidy ## tidy and distclean $(PROJ_DIRS)
	for dir in $(PROJ_DIRS); do \
	    $(MAKE) -C $$dir distclean; \
	done

##@ Help commands

.PHONY: readme
readme: ## view README.md using leaf
	leaf ./README.md

.PHONY: help
help: ## display this help
	@awk 'BEGIN {FS = ":.*##";                                            		\
		printf "Usage: $(MAKE_SELF) \033[36m<target>\033[0m\n"} /^[a-zA-Z_-]+:.*?##/ 	\
		{ printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2 } /^##@/            	\
		{ printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } '                  	\
		$(MAKEFILE_LIST)

#!/usr/bin/make -f
MAKE_SELF := $(notdir $(MAKE)) -f $(lastword $(MAKEFILE_LIST))
################################################################################
# FPGA application makefile
# Author: mpab
# Copyright (c) 2026-, mpab
# All rights reserved.
#
################################################################################
env_mk := $(realpath $(dir $(lastword $(MAKEFILE_LIST))))/env.mk
include $(env_mk)

PROJ_DIRS := vivado vitis
.PHONY: $(PROJ_DIRS)
all: $(PROJ_DIRS)

$(PROJ_DIRS):
	$(MAKE) -C $@

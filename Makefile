MAKEFLAGS += --no-builtin-rules --no-builtin-variables
.SUFFIXES:

CC = cc

CSTDFLAGS = -std=c89 -pedantic-errors
CWARNFLAGS = -Wall -Wextra -Wunused -Wswitch-enum -Werror
CDBGFLAGS = -g -O0
CDEPSFLAGS = -MMD -MP
CRELEASEFLAGS = -O2 -s # -march=native

RELEASE ?= 0

ifeq ($(RELEASE),1)
CFLAGS = $(CSTDFLAGS) $(CRELEASEFLAGS)
else
CFLAGS = $(CSTDFLAGS) $(CWARNFLAGS) $(CDBGFLAGS) $(CDEPSFLAGS)
endif

LDFLAGS =

BUILDDIR = build
CACHEDIR = .cache

SRCS := $(shell find src -name '*.c' -type f)
OBJS := $(patsubst src/%.c,$(CACHEDIR)/%.o,$(SRCS))

OBJDIRS := $(sort $(dir $(OBJS)))

DEPS := $(OBJS:%.o=%.d)

PROGRAM = # $(BUILDDIR)/something

.PHONY: all run clean gf2 gdb

all: $(PROGRAM) 
	@echo "$< builded"

$(PROGRAM): $(OBJS) | $(BUILDDIR)
	@echo " LD      " $@
	@$(CC) $^ -o $@ $(LDFLAGS)

$(OBJS): $(CACHEDIR)/%.o: src/%.c | $(CACHEDIR) $(OBJDIRS)
	@echo " CC      " $@
	@$(CC) $(CFLAGS) -c $< -o $@

$(BUILDDIR):
	@mkdir -p $@

$(CACHEDIR):
	@mkdir -p $@

$(OBJDIRS):
	@mkdir -p $@

run: $(PROGRAM) 
	@./$<

clean:
	@rm -rfv $(BUILDDIR) $(CACHEDIR)

gf2: $(PROGRAM)
	@gf2 ./$<

gdb: $(PROGRAM)
	@gdb ./$<

-include $(DEPS)


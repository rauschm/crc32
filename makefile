ifneq ($(and $(filter $(OS),Windows_NT),$(filter $(shell echo 'a'),'a')),)
  QUOTE   := "
  CP      := copy
  RM      := del /F 2>nul
else
  QUOTE   := '
  CP      := cp
  RM      := rm -f
endif

ifeq ($(OS),Windows_NT)
  EXE     := .exe
  BIN_DIR := ..\..\bin\.
else
  EXE     :=
  BIN_DIR := ../../bin/.
endif

ifneq ($(and $(filter $(OS),Windows_NT),$(filter $(origin CC),default)),)
  CC      := cl
  CFLAGS  := /nologo /D_CRT_SECURE_NO_WARNINGS /O2 /MD /link setargv.obj /out:
  OBJ     := .obj
else
  CFLAGS  := -s -O2 -o 
  OBJ     := .o
endif

PROTO_GEN := $(QUOTE)BEGIN{binmode STDOUT}$$b=/^[A-Za-z].+(?:[(,]|\)\s*\{?)$$/||$$b;if($$b){chomp;s/^\s+//;s/,$$/, /;s/\s*\{$$//;if(s/\)$$/)\x3b\n/){$$b=0};print}$(QUOTE)

.PHONY : clean install

PROJ = $(notdir $(CURDIR))

$(PROJ)$(EXE) : $(PROJ).c
	@perl -ne $(PROTO_GEN) $(PROJ).c > $(PROJ)_proto.h
	$(CC) $(PROJ).c $(CFLAGS)$(PROJ)$(EXE)

clean :
	@$(RM) $(PROJ)$(EXE) $(PROJ)$(OBJ) $(PROJ)_proto.h

install : $(PROJ)$(EXE)
	@$(CP) $(PROJ)$(EXE) $(BIN_DIR)

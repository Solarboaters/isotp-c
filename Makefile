include vars.mk

CFLAGS := -Wall -g -ggdb $(STD)
LDFLAGS := -shared
BIN := ./bin
HOSTCC ?= cc
HOSTCFLAGS ?= -Wall -std=$(CSTD)

.PHONY: all clean fPIC no_opt $(BIN)/$(LIB_NAME) $(BIN)/$(LIB_NAME).$(MAJOR_VER) $(BIN)/$(LIB_NAME).$(MAJOR_VER).$(MINOR_VER).$(REVISION) travis check

###
# BEGIN TARGETS
###

###
# Builds all library artifacts
###    
all: $(BIN)/$(LIB_NAME)
	@printf "########## BUILT $^ ##########\n\n\n"
	
fPIC: CFLAGS += "-fPIC"
	
travis: fPIC all check

# Run the callback-based regression on the host, even when cross-compiling.
check: | $(BIN)
	$(HOSTCC) $(HOSTCFLAGS) -UNDEBUG -I. isotp.c tests/test_send_failure.c -o $(BIN)/test_send_failure
	$(BIN)/test_send_failure

$(BIN):
	mkdir -p $@

###
# Builds all targets w/o optimisations enabled
###
no_opt: CFLAGS += -g -O0 all

###
# Removes all build artifacts
###
clean:
	-rm -f *.o $(BIN)/$(LIB_NAME)* $(BIN)/test_send_failure

###
# Builds all library artifacts, including all symlinks.
###
$(BIN)/$(LIB_NAME): $(BIN)/$(LIB_NAME).$(MAJOR_VER)
	-ln -s $^ $@
	@printf "Linked $^ --> $@...\n"

###
# Builds the shared object along with one symlink
###
$(BIN)/$(LIB_NAME).$(MAJOR_VER): $(BIN)/$(LIB_NAME).$(MAJOR_VER).$(MINOR_VER).$(REVISION)
	-ln -s $^ $@
	@printf "Linked $^ --> $@...\n"

$(BIN)/$(LIB_NAME).$(MAJOR_VER).$(MINOR_VER).$(REVISION): libisotp.o | $(BIN)
	${COMP} $^ -o $@ ${LDFLAGS}
	
###
# Compiles the isotp.c TU to an object file. 
###
libisotp.o: isotp.c
	${COMP} -c $^ -o $@ ${CFLAGS}
	
install: all
	@printf "Installing $(LIB_NAME) to $(INSTALL_DIR)...\n"
	cp $(BIN)/$(LIB_NAME)* $(INSTALL_DIR)
	@printf "Library was installed...\n"

###
# END TARGETS
###


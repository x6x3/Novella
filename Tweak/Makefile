# Theos optimisations

ARCHS = arm64

ifeq ($(ROOTLESS),1)
	TARGET = iphone:clang:latest:15.0
endif

# Processes die if they are killed

INSTALL_TARGET_PROCESSES = Fight\ Club\ 5

# Build Jinx as its own Swift module (see jinx.sh)

JINX_OUT = $(CURDIR)/.jinx-build
JINX_SDK = $(or $(SYSROOT),$(THEOS)/sdks/iPhoneOS16.0.sdk)
$(shell sh "$(CURDIR)/jinx.sh" "$(JINX_SDK)" "$(ROOTLESS)")

ifeq ($(ROOTLESS),1)
JINX_DEFS = -DJINX_ROOTLESS
endif

# Define included files, imported frameworks, etc.

LIBRARY_NAME = Novella
$(LIBRARY_NAME)_FILES = Sources/load.s $(shell find Sources/$(LIBRARY_NAME) -name '*.swift')
$(LIBRARY_NAME)_SWIFTFLAGS = -I $(JINX_OUT) $(JINX_DEFS)
$(LIBRARY_NAME)_OBJ_FILES = $(JINX_OUT)/Jinx.o
$(LIBRARY_NAME)_INSTALL_PATH = /Library/MobileSubstrate/DynamicLibraries

# Theos makefiles to include

include $(THEOS)/makefiles/common.mk
include $(THEOS_MAKE_PATH)/aggregate.mk
include $(THEOS_MAKE_PATH)/library.mk

# Stage the MobileSubstrate filter next to the dylib

internal-stage::
	@$(PRINT_FORMAT_MAKING) "Staging MobileSubstrate filter"
	$(ECHO_NOTHING)mkdir -p "$(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries"$(ECHO_END)
	$(ECHO_NOTHING)cp $(LIBRARY_NAME).plist "$(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries/$(LIBRARY_NAME).plist"$(ECHO_END)

# Rootless support? with a question mark

ifeq ($(ROOTLESS),1)
$(LIBRARY_NAME)_CFLAGS += -DJINX_ROOTLESS
DYLIB_PATH = $(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries/$(LIBRARY_NAME).dylib

internal-stage::
	@$(PRINT_FORMAT_MAKING) "Patching load commands for $(LIBRARY_NAME)"
	
	$(ECHO_NOTHING)for fw in $($(LIBRARY_NAME)_EXTRA_FRAMEWORKS); do \
		install_name_tool -change /Library/Frameworks/$$fw.framework/$$fw \
		/var/jb/Library/Frameworks/$$fw.framework/$$fw \
		"$(DYLIB_PATH)" > /dev/null 2>&1 ; \
	done$(ECHO_END)
	
	$(ECHO_NOTHING)for lib in $($(LIBRARY_NAME)_LIBRARIES); do \
		install_name_tool -change /usr/lib/lib$$lib.dylib \
		/var/jb/usr/lib/lib$$lib.dylib \
		"$(DYLIB_PATH)" > /dev/null 2>&1 ; \
	done$(ECHO_END)
	
	@$(PRINT_FORMAT_MAKING) "Re-signing $(LIBRARY_NAME)"
	
	$(ECHO_NOTHING)ldid -S "$(DYLIB_PATH)"$(ECHO_END)
endif

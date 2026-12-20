bin_PROGRAMS = setusergroups
setusergroups_SOURCES = setusergroups.c
man_MANS=setusergroups.1

TESTS = t/basic.sh t/root.sh
AM_TESTS_ENVIRONMENT = SETUSERGROUPS=$(abs_builddir)/setusergroups; export SETUSERGROUPS;
EXTRA_DIST = $(man_MANS) $(TESTS) README.pod

# Regenerate the man page from README.pod only when making a release tarball,
# so that building from source never depends on pod2man.
POD2MAN_FLAGS = --name=setusergroups --section=1 --center="User Commands" --release="$(PACKAGE_STRING)"

dist-hook:
	rm -f $(distdir)/setusergroups.1
	pod2man $(POD2MAN_FLAGS) $(srcdir)/README.pod > $(distdir)/setusergroups.1

update-man:
	pod2man $(POD2MAN_FLAGS) $(srcdir)/README.pod > $(srcdir)/setusergroups.1

.PHONY: update-man

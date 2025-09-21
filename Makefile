.SILENT:
.PHONY: install
## Installs things and make project ready to develop.
install:
	npm install

BRANCH := $(shell git symbolic-ref --short HEAD)
VERSION := $(shell echo $(BRANCH) | sed -E 's/(release|hotfix)\///g')
.SILENT:
.PHONY: _is-versioned-branch
_is-versioned-branch:
	if [ ! "$(shell echo $(BRANCH) | grep -E "^(release|hotfix)/[0-9]+\.[0-9]+\.[0-9]+$$")" ]; then \
		echo 'Current branch name does not match to `/^(release|hotfix)/[0-9]+\.[0-9]+\.[0-9]+$$/`. Aborted'; \
		exit 1; \
	fi

.SILENT:
.PHONY: _version-readme
# Bump up version of `README.md` based on git-flow's release branch name.
_version-readme: _is-versioned-branch
	sed -i -E 's/(https\:\/\/img\.shields\.io\/badge\/version\-)([0-9]+\.[0-9]+\.[0-9]+)/\1$(VERSION)/g' ./README.md
	echo Bumped up \`README.md\` to $(VERSION).

.SILENT:
.PHONY: _version-package
# Bump up version of `package.json` based on git-flow's release branch name.
_version-package: _is-versioned-branch
	sed -i -E 's/("version": )("[0-9]+\.[0-9]+\.[0-9]+")/\1"$(VERSION)"/g' ./package.json
	echo Bumped up \`package.json\` to $(VERSION).

.SILENT:
.PHONY: version
## Bump up version based on git-flow's release branch name.
version: _version-readme _version-package

.DEFAULT_GOAL := help
.SILENT:
.PHONY: help
help:
	@echo "$$(tput setaf 2)Available rules:$$(tput sgr0)";sed -ne"/^## /{h;s/.*//;:d" -e"H;n;s/^## /---/;td" -e"s/:.*//;G;s/\\n## /===/;s/\\n//g;p;}" ${MAKEFILE_LIST}|awk -F === -v n=$$(tput cols) -v i=4 -v a="$$(tput setaf 6)" -v z="$$(tput sgr0)" '{printf"- %s%s%s\n",a,$$1,z;m=split($$2,w,"---");l=n-i;for(j=1;j<=m;j++){l-=length(w[j])+1;if(l<= 0){l=n-i-length(w[j])-1;}printf"%*s%s\n",-i," ",w[j];}}'
#!/usr/bin/env bash

BAO_VERSION="2.4.4"

curl -sL "https://github.com/openbao/openbao/releases/download/v${BAO_VERSION}/bao_${BAO_VERSION}_Linux_x86_64.tar.gz" | tar xvzf - bao

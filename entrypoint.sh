#!/bin/sh
set -eu
umask 077
mkdir -p /root/.pine
pine init --yes </dev/null
exec pine start

#!/bin/bash
set -e
mkdir -p teams/$1
sed "s/TEAM/$1/g" templates/team/team.yaml > teams/$1/team.yaml
echo "resources: [team.yaml]" > teams/$1/kustomization.yaml
echo "Please open a pull request with the directory teams/$1"

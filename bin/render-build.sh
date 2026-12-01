#!/usr/bin/env bash
# Build script used by Render (see render.yaml).
set -o errexit

bundle install
bundle exec rails assets:precompile
bundle exec rails assets:clean
bundle exec rails db:migrate
# seeds are idempotent: they do nothing once users exist
bundle exec rails db:seed

source "https://rubygems.org"

# Rails 8
gem "rails", "~> 8.0.0"

# Rails 8 default asset pipeline (serves app/assets/*)
gem "propshaft"

# Use JavaScript with ESM import maps [https://github.com/rails/importmap-rails]
gem "importmap-rails"

# HAML templates
gem "haml", "~> 6.3"

# has_secure_password (salted + hashed passwords)
gem "bcrypt", "~> 3.1.7"

# Use the Puma web server
gem "puma", ">= 5.0"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

group :development, :test do
  # SQLite is enough for development and test
  gem "sqlite3", ">= 2.1"
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
end

group :production do
  # PostgreSQL in production (Render)
  gem "pg", "~> 1.5"
end

group :development do
  gem "web-console"
end

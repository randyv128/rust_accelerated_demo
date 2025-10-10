# Rust Accelerated Rails Demo

A Rails application demonstrating Rust-accelerated gems for improved performance.

## Prerequisites

* Ruby 3.2+ (see `.ruby-version`)
* Rust toolchain (for building the Rust-accelerated gem)
* Bundler gem

### Installing Rust

If you don't have Rust installed:

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
source ~/.cargo/env
```

## Development Setup

This project includes local path gems that need to be built before the application can run. We've automated this process for you.

### Quick Setup (Recommended)

```bash
# Clone the repository
git clone <repository-url>
cd rust_accelerated_demo

# Run the automated setup script
bin/setup
```

The `bin/setup` script will:
1. Build all local path gems (including Rust extensions)
2. Install all dependencies with `bundle install`
3. Set up the database
4. Clear logs and temp files

### Manual Setup

If you prefer to run steps manually:

```bash
# 1. Build local gems first
ruby script/build-local-gems

# 2. Install dependencies
bundle install

# 3. Set up database
bin/rails db:prepare

# 4. Start the server
bin/rails server
```

### Working with Local Gems

This project uses local path gems defined in the Gemfile. The gems need to be built before use:

```bash
# Build local gems first (required for new setup or after gem changes)
ruby script/build-local-gems

# Then use bundle normally
bundle install
bundle update

# All bundle commands work normally after building:
bundle exec rails server
bundle --version
bundle check
```

### New Developer Workflow

For new developers joining the project:

1. **Initial Setup**: Run `bin/setup` (builds gems and installs dependencies)
2. **Daily Development**: Use `bundle install` and `bundle update` normally
3. **After Gem Changes**: Run `ruby script/build-local-gems` then `bundle install`

## Local Gems in this Project

* **rust_accelerated_gem** (`./rust_accelerated_gem/`) - A Rust-accelerated gem for performance-critical operations

## Available Rake Tasks

```bash
# Build all local path gems
rake gems:build

# Build and install local gems to system (for development)
rake gems:build_and_install

# Clean all local gem builds
rake gems:clean
```

## Running the Application

```bash
# Start the Rails server
bin/rails server

# Run tests
bin/rails test

# Run system tests
bin/rails test:system
```

## Troubleshooting

### Gem Build Failures

If local gems fail to build:

1. Ensure Rust is installed and up to date:
   ```bash
   rustc --version
   cargo --version
   ```

2. Check that you have the necessary build tools:
   ```bash
   # On macOS
   xcode-select --install
   
   # On Ubuntu/Debian
   sudo apt-get install build-essential
   ```

3. Clean and rebuild:
   ```bash
   rake gems:clean
   ruby script/build-local-gems
   ```

### Bundle Install Issues

If `bundle install` fails after building gems:

1. Try clearing the bundle cache:
   ```bash
   bundle clean --force
   bundle install
   ```

2. Or reset bundler completely:
   ```bash
   rm -rf vendor/bundle .bundle/config Gemfile.lock
   bundle install
   ```

## Development Workflow

1. Make changes to local gems in their respective directories
2. Build the gems: `ruby script/build-local-gems`
3. Run `bundle install` to pick up the changes
4. Test your changes
5. Commit both the gem changes and any Gemfile.lock updates

## Deployment

For production deployment, ensure that:
1. All local gems are built and their `.gem` files are available
2. The production environment has the necessary build tools for any native extensions
3. Consider pre-building gems in your CI/CD pipeline

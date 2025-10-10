# frozen_string_literal: true

namespace :gems do
  desc "Build all local path gems"
  task :build do
    # Find project root without loading Rails
    project_root = defined?(Rails) ? Rails.root : Pathname.new(File.expand_path('../..', __dir__))
    script_path = project_root.join('script', 'build-local-gems')
    success = system("ruby #{script_path}")
    exit(1) unless success
  end
  
  desc "Build and install all local path gems (for development setup)"
  task :build_and_install => :build do
    # Find project root
    project_root = defined?(Rails) ? Rails.root : Pathname.new(File.expand_path('../..', __dir__))
    gemfile_path = project_root.join('Gemfile')
    
    return unless File.exist?(gemfile_path)
    
    gemfile_content = File.read(gemfile_path)
    
    path_gems = []
    gemfile_content.scan(/gem\s+["']([^"']+)["'].*path:\s*["']([^"']+)["']/) do |name, path|
      full_path = project_root.join(path).to_s
      path_gems << { name: name, path: full_path }
    end
    
    return if path_gems.empty?
    
    puts "Installing built gems to local gem repository..."
    
    path_gems.each do |gem_info|
      pkg_dir = File.join(gem_info[:path], 'pkg')
      next unless Dir.exist?(pkg_dir)
      
      gem_files = Dir.glob(File.join(pkg_dir, "#{gem_info[:name]}-*.gem"))
      if gem_files.any?
        latest_gem = gem_files.max_by { |f| File.mtime(f) }
        puts "Installing #{File.basename(latest_gem)}..."
        system("gem install #{latest_gem}")
      end
    end
  end
  
  desc "Clean all local path gems"
  task :clean do
    # Find project root
    project_root = defined?(Rails) ? Rails.root : Pathname.new(File.expand_path('../..', __dir__))
    gemfile_path = project_root.join('Gemfile')
    
    return unless File.exist?(gemfile_path)
    
    gemfile_content = File.read(gemfile_path)
    
    path_gems = []
    gemfile_content.scan(/gem\s+["']([^"']+)["'].*path:\s*["']([^"']+)["']/) do |name, path|
      full_path = project_root.join(path).to_s
      path_gems << { name: name, path: full_path }
    end
    
    path_gems.each do |gem_info|
      puts "Cleaning #{gem_info[:name]} at #{File.basename(gem_info[:path])}"
      
      Dir.chdir(gem_info[:path]) do
        system("rake clean") if File.exist?('Rakefile')
      end
    end
  end
end
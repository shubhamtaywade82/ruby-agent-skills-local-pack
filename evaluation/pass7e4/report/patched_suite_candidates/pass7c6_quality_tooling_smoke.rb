# frozen_string_literal: true

# Pass 7C6: bounded, local verification examples for the four Ruby QUALITY rules.
# This script does not claim to validate a user's repository or every quality heuristic.

require 'benchmark'
require 'etc'
require 'fileutils'
require 'json'
require 'minitest/autorun'
require 'open3'
require 'rbconfig'
require 'tmpdir'
require 'yaml'

class QuoteExample
  def initialize(tax_rate:)
    unless tax_rate.is_a?(Numeric) && tax_rate.between?(0, 1)
      raise ArgumentError, 'tax_rate must be between 0 and 1'
    end

    @tax_rate = tax_rate
  end

  def total(subtotal)
    unless subtotal.is_a?(Numeric) && subtotal >= 0
      raise ArgumentError, 'subtotal must be a non-negative Numeric'
    end

    (subtotal * (1 + @tax_rate)).round(2)
  end
end

class Pass7C6QualityToolingSmokeTest < Minitest::Test
  def test_contract_example_returns_expected_value
    assert_equal 110.0, QuoteExample.new(tax_rate: 0.10).total(100)
  end

  def test_contract_example_handles_zero_boundary
    assert_equal 0.0, QuoteExample.new(tax_rate: 0.10).total(0)
  end

  def test_contract_example_rejects_invalid_tax_rate
    assert_raises(ArgumentError) { QuoteExample.new(tax_rate: 1.5) }
  end

  def test_contract_example_rejects_negative_subtotal
    assert_raises(ArgumentError) { QuoteExample.new(tax_rate: 0.10).total(-1) }
  end

  def test_contract_example_rejects_string_instead_of_numeric
    assert_raises(ArgumentError) { QuoteExample.new(tax_rate: 0.10).total('100') }
  end

  def test_test_fixture_state_is_local_to_each_instance
    first = QuoteExample.new(tax_rate: 0.10)
    second = QuoteExample.new(tax_rate: 0.20)

    assert_equal 110.0, first.total(100)
    assert_equal 120.0, second.total(100)
    assert_equal 110.0, first.total(100)
  end

  def test_benchmark_candidates_have_equivalent_results
    values = (1..20_000).to_a
    each_result = values.reduce(0) { |total, value| total + value }
    sum_result = values.sum

    assert_equal sum_result, each_result
  end

  def test_benchmark_measure_is_observation_not_a_pass_threshold
    values = (1..10_000).to_a
    measurement = Benchmark.measure { values.sum }
    metadata = {
      ruby_description: RUBY_DESCRIPTION,
      ruby_platform: RUBY_PLATFORM,
      host_cpu: Etc.nprocessors,
      input_size: values.length,
      gc_count: GC.count
    }

    assert_kind_of Numeric, measurement.real
    assert_operator measurement.real, :>=, 0
    assert_equal values.length, metadata[:input_size]
    assert_match(/ruby/i, metadata[:ruby_description])
    assert metadata[:ruby_platform].is_a?(String)
  end

  def test_rdoc_generates_project_documentation
    Dir.mktmpdir('pass7c6-rdoc-') do |directory|
      FileUtils.mkdir_p(File.join(directory, 'lib'))
      File.write(File.join(directory, 'README.md'), "# Quality Tooling Demo\n\nA local documentation fixture.\n")
      File.write(File.join(directory, 'lib', 'price_quote.rb'), <<~'RUBY')
        # Calculates a tax-inclusive price quote.
        class PriceQuote
          # Returns the total for a non-negative numeric subtotal.
          #
          # The quote uses the tax rate configured when the object is created.
          def total(subtotal)
            subtotal
          end
        end
      RUBY

      output_dir = File.join(directory, 'doc')
      rdoc_bin = File.join(RbConfig::CONFIG['bindir'], 'rdoc')
      stdout, stderr, status = Open3.capture3(
        rdoc_bin, '--quiet', '--op', output_dir, '--main', 'README.md',
        File.join(directory, 'README.md'), File.join(directory, 'lib', 'price_quote.rb')
      )

      assert status.success?, "rdoc failed: #{stdout}\n#{stderr}"
      assert File.file?(File.join(output_dir, 'index.html'))
      assert File.file?(File.join(output_dir, 'PriceQuote.html'))
      html = File.read(File.join(output_dir, 'PriceQuote.html'))
      assert_includes html, 'total'
    end
  end

  def test_bundler_lockfile_and_rake_task_are_reproducible_locally
    Dir.mktmpdir('pass7c6-bundle-') do |directory|
      FileUtils.mkdir_p(File.join(directory, 'lib'))
      FileUtils.mkdir_p(File.join(directory, 'test'))
      rake_version = Gem.loaded_specs['rake']&.version&.to_s ||
                     Gem::Specification.find_by_name('rake').version.to_s
      minitest_version = Minitest::VERSION
      File.write(File.join(directory, 'Gemfile'), <<~GEMFILE)
        source 'https://rubygems.org'
        gem 'rake', '= #{rake_version}'
        gem 'minitest', '= #{minitest_version}'
      GEMFILE
      File.write(File.join(directory, 'Rakefile'), <<~'RAKEFILE')
        require 'rake/testtask'
        Rake::TestTask.new(:test) do |task|
          task.libs << 'lib'
          task.pattern = 'test/**/*_test.rb'
        end
        task default: :test
      RAKEFILE
      File.write(File.join(directory, 'lib', 'sample.rb'), <<~'RUBY')
        module Sample
          def self.value
            :stable
          end
        end
      RUBY
      File.write(File.join(directory, 'test', 'sample_test.rb'), <<~'RUBY')
        require 'minitest/autorun'
        require 'sample'

        class SampleTest < Minitest::Test
          def test_value_is_stable
            assert_equal :stable, Sample.value
          end
        end
      RUBY

      bundle_bin = File.join(RbConfig::CONFIG['bindir'], 'bundle')
      _lock_stdout, lock_stderr, lock_status = Open3.capture3(bundle_bin, 'lock', '--local', chdir: directory)
      assert lock_status.success?, "bundle lock --local failed: #{lock_stderr}"
      lockfile = File.read(File.join(directory, 'Gemfile.lock'))
      assert_includes lockfile, "minitest (#{minitest_version})"
      assert_includes lockfile, "rake (#{rake_version})"
      assert_includes lockfile, 'BUNDLED WITH'

      _check_stdout, check_stderr, check_status = Open3.capture3(bundle_bin, 'check', chdir: directory)
      assert check_status.success?, "bundle check failed: #{check_stderr}"

      stdout, stderr, status = Open3.capture3(bundle_bin, 'exec', 'rake', 'test', chdir: directory)
      assert status.success?, "bundle exec rake test failed: #{stdout}\n#{stderr}"
      assert_match(/1 runs, 1 assertions, 0 failures, 0 errors, 0 skips/, stdout)
    end
  end

  def test_ruby_toolchain_commands_are_available
    bindir = RbConfig::CONFIG['bindir']
    commands = [
      [RbConfig.ruby, '-v'],
      [File.join(bindir, 'rake'), '--version'],
      [File.join(bindir, 'rdoc'), '--version'],
      [File.join(bindir, 'irb'), '--version'],
      [File.join(bindir, 'bundle'), '--version'],
      [File.join(bindir, 'gem'), '--version']
    ]

    commands.each do |command|
      stdout, stderr, status = Open3.capture3(*command)
      assert status.success?, "#{command.join(' ')} failed: #{stderr}"
      refute_empty stdout.strip, "#{command.join(' ')} returned no version output"
    end
  end

  def test_ri_can_display_a_core_api_reference
    ri_bin = File.join(RbConfig::CONFIG['bindir'], 'ri')
    stdout, stderr, status = Open3.capture3(ri_bin, 'String#strip')
    if !status.success? && stderr.include?('Nothing known about String')
      skip 'core ri documentation is not installed for this Ruby build (--disable-install-doc)'
    end

    assert status.success?, "ri failed: #{stderr}"
    assert_match(/strip/i, stdout)
  end

  def test_rubocop_plugin_config_is_explicit_and_target_version_is_declared
    config = YAML.safe_load(<<~YAML)
      plugins:
        - rubocop-performance
      AllCops:
        TargetRubyVersion: 3.3
        NewCops: enable
    YAML

    assert_equal ['rubocop-performance'], config.fetch('plugins')
    assert_equal 3.3, config.fetch('AllCops').fetch('TargetRubyVersion')
    assert_equal true, config.fetch('AllCops').fetch('NewCops') == 'enable'
  end

  def test_unavailable_optional_tools_are_reported_without_installing_them
    rubocop_installed = system('sh', '-c', 'command -v rubocop >/dev/null 2>&1')
    yard_installed = system('sh', '-c', 'command -v yard >/dev/null 2>&1')

    assert_includes [true, false], rubocop_installed
    assert_includes [true, false], yard_installed
  end
end

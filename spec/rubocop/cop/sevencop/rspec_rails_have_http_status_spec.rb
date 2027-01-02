# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Sevencop::RSpecRailsHaveHttpStatus, :config do
  context 'with `have_http_status`' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        it 'creates a new post' do
          expect { subject }.to change(Post, :count).by(1)
          expect(response).to have_http_status(200)
        end
      RUBY
    end
  end

  context 'with `redirect_to`' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        it 'creates a new post' do
          expect { subject }.to change(Post, :count).by(1)
          expect(response).to redirect_to(posts_path)
        end
      RUBY
    end
  end

  context 'without status check method' do
    it 'registers offense' do
      expect_offense(<<~RUBY)
        it 'creates a new post' do
        ^^^^^^^^^^^^^^^^^^^^^^^^^^ Always check status code with `have_http_status`.
          expect { subject }.to change(Post, :count).by(1)
        end
      RUBY
    end
  end

  context 'without AdditionalStatusCheckMethods' do
    it 'registers an offense for `assert_response_schema_confirm(200)`' do
      expect_offense(<<~RUBY)
        it do
        ^^^^^ Always check status code with `have_http_status`.
          assert_response_schema_confirm(200)
        end
      RUBY
    end
  end

  context 'with a single method name as a string' do
    let(:cop_config) do
      { 'AdditionalStatusCheckMethods' => 'check_status' }
    end

    it 'registers an offense only for the partial method name' do
      expect_offense(<<~RUBY)
        it do
          check_status(200)
        end

        it do
        ^^^^^ Always check status code with `have_http_status`.
          status(200)
        end
      RUBY
    end
  end

  context 'with AdditionalStatusCheckMethods' do
    include_context 'ruby 3.3'

    let(:cop_config) do
      { 'AdditionalStatusCheckMethods' => %w[assert_response_schema_confirm check_status] }
    end

    it 'accepts each configured method with a status argument' do
      expect_no_offenses(<<~RUBY)
        it do
          assert_response_schema_confirm(200)
        end

        it do
          check_status(expected_status, response)
        end
      RUBY
    end

    it 'registers an offense for `assert_response_schema_confirm`' do
      expect_offense(<<~RUBY)
        it do
        ^^^^^ Always check status code with `have_http_status`.
          assert_response_schema_confirm
        end
      RUBY
    end

    it 'registers an offense for `assert_response_schema_confirm(nil)`' do
      expect_offense(<<~RUBY)
        it do
        ^^^^^ Always check status code with `have_http_status`.
          assert_response_schema_confirm(nil)
        end
      RUBY
    end

    it 'registers an offense for a parenthesized nil' do
      expect_offense(<<~RUBY)
        it do
        ^^^^^ Always check status code with `have_http_status`.
          assert_response_schema_confirm((nil))
        end
      RUBY
    end

    it 'registers an offense for anonymous positional argument forwarding' do
      expect_offense(<<~RUBY)
        def test(*)
          it do
          ^^^^^ Always check status code with `have_http_status`.
            check_status(*)
          end
        end
      RUBY
    end

    it 'registers an offense for `check_status(response: response)`' do
      expect_offense(<<~RUBY)
        it do
        ^^^^^ Always check status code with `have_http_status`.
          check_status(response: response)
        end
      RUBY
    end

    it 'registers an offense for `client.check_status(200)`' do
      expect_offense(<<~RUBY)
        it do
        ^^^^^ Always check status code with `have_http_status`.
          client.check_status(200)
        end
      RUBY
    end
  end
end

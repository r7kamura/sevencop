# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Sevencop::RSpecRequestDescriber, :config do
  %i[delete get head patch post put].each do |verb|
    context "when calling #{verb} directly" do
      it 'registers an offense' do
        expect_offense(<<~RUBY, verb: verb.to_s)
          #{verb} '/users'
          ^{verb} Describe the endpoint (e.g. `GET /users`) and call `subject` with rspec-request_describer.
        RUBY
      end
    end
  end

  context 'when passing a route helper and request options to self.post' do
    it 'registers an offense' do
      expect_offense(<<~RUBY)
        self.post users_path, params: { name: 'Alice' }
             ^^^^ Describe the endpoint (e.g. `GET /users`) and call `subject` with rspec-request_describer.
      RUBY
    end
  end

  context 'when the path is interpolated' do
    it 'registers an offense' do
      expect_offense(<<~'RUBY')
        get "/users/#{user.id}"
        ^^^ Describe the endpoint (e.g. `GET /users`) and call `subject` with rspec-request_describer.
      RUBY
    end
  end

  context 'when the path is a local variable' do
    it 'registers an offense' do
      expect_offense(<<~RUBY)
        path = '/users'
        get path
        ^^^ Describe the endpoint (e.g. `GET /users`) and call `subject` with rspec-request_describer.
      RUBY
    end
  end

  context 'when rspec-request_describer sends the request through subject' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        RSpec.describe 'GET /users' do
          it 'returns 200' do
            subject
            expect(response).to have_http_status(200)
          end
        end
      RUBY
    end
  end

  context 'when another object receives the call' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        client.get '/users'
      RUBY
    end
  end

  context 'when another object receives the call via safe navigation' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        client&.post '/users'
      RUBY
    end
  end

  context 'when post is called without arguments' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        post.id
      RUBY
    end
  end

  context 'when head receives a status symbol' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        head :ok
      RUBY
    end
  end

  context 'when delete receives a symbol key' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        delete :key
      RUBY
    end
  end

  context 'when the local variable name does not suggest a path' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        key = :name
        delete key
      RUBY
    end
  end

  context 'when the instance variable name does not suggest a path' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        get @key
      RUBY
    end
  end

  context 'when the string is not a path or URL' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        get 'key'
      RUBY
    end
  end

  context 'when only request options are passed' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        post params: {}
      RUBY
    end
  end

  context 'when the call takes a block' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        get '/users' do
        end
      RUBY
    end
  end

  context 'when the HTTP verb is not supported' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        options '/users'
      RUBY
    end
  end
end

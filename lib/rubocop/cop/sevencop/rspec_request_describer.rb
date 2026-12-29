# frozen_string_literal: true

module RuboCop
  module Cop
    module Sevencop
      # Use rspec-request_describer to send requests with `subject`.
      #
      # @see https://github.com/r7kamura/rspec-request_describer
      #
      # @example
      #   # bad
      #   RSpec.describe 'GET /users' do
      #     it 'returns 200' do
      #       get '/users'
      #       expect(response).to have_http_status(200)
      #     end
      #   end
      #
      #   # good
      #   RSpec.describe 'GET /users' do
      #     it 'returns 200' do
      #       subject
      #       expect(response).to have_http_status(200)
      #     end
      #   end
      class RSpecRequestDescriber < Base
        MSG = 'Describe the endpoint (e.g. `GET /users`) and call `subject` with rspec-request_describer.'

        PATH_PREFIX = %r{\A(?:/|https?://)}
        PATH_NAME = /(?:^|@|_)(?:path|url)$/

        RESTRICT_ON_SEND = %i[
          delete
          get
          head
          patch
          post
          put
        ].freeze

        def on_send(node)
          return unless node.receiver.nil? || node.receiver.self_type?
          return if node.block_literal?
          return unless request_path?(node.first_argument)
          return unless node.arguments.drop(1).all?(&:hash_type?)

          add_offense(node.loc.selector)
        end
        alias on_csend on_send

        private

        # @!method request_path?(node)
        def_node_matcher :request_path?, <<~PATTERN
          {
            (str PATH_PREFIX)
            (dstr (str PATH_PREFIX) ...)
            (send _ PATH_NAME ...)
            ({lvar ivar} PATH_NAME)
          }
        PATTERN
      end
    end
  end
end

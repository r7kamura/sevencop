# frozen_string_literal: true

module RuboCop
  module Cop
    module Sevencop
      # Check the HTTP response status in each example.
      #
      # By default, `have_http_status` and `redirect_to` count as status checks.
      # Use `AdditionalStatusCheckMethods` to list helpers that take the expected
      # status as their first argument. Call them without an explicit receiver.
      # The first argument must be positional and cannot be a literal `nil`,
      # a hash, or a splat. The cop does not evaluate expressions at runtime.
      #
      # @example
      #   # bad
      #   it 'creates a new post' do
      #     expect { subject }.to change(Post, :count).by(1)
      #   end
      #
      #   # good
      #   it 'creates a new post' do
      #     expect { subject }.to change(Post, :count).by(1)
      #     expect(response).to have_http_status(200)
      #   end
      #
      #   # good
      #   it 'creates a new post' do
      #     expect { subject }.to change(Post, :count).by(1)
      #     expect(response).to redirect_to(posts_path)
      #   end
      #
      # @example AdditionalStatusCheckMethods: [assert_response_schema_confirm]
      #   # bad
      #   it do
      #     assert_response_schema_confirm
      #   end
      #
      #   # good
      #   it do
      #     assert_response_schema_confirm(200)
      #   end
      class RSpecRailsHaveHttpStatus < Base
        MSG = 'Always check status code with `have_http_status`.'

        EXAMPLE_METHOD_NAMES = %i[
          example
          it
          specify
        ].to_set.freeze

        STATUS_CHECK_METHOD_NAMES = %i[
          have_http_status
          redirect_to
        ].to_set.freeze

        # @param [RuboCop::AST::BlockNode] node
        # @return [void]
        def on_block(node) # rubocop:disable InternalAffairs/NumblockHandler
          return unless example_method?(node)
          return if including_status_check_method?(node)

          add_offense(node)
        end

        private

        # @!method example_method?(node)
        #   @param [RuboCop::AST::BlockNode] node
        #   @return [Boolean]
        def_node_matcher :example_method?, <<~PATTERN
          (block (send nil? EXAMPLE_METHOD_NAMES ...) ...)
        PATTERN

        # @!method including_status_check_method?(node)
        #   @param [RuboCop::AST::BlockNode] node
        #   @return [Boolean]
        def_node_search :including_status_check_method?, <<~PATTERN
          {
            (send nil? STATUS_CHECK_METHOD_NAMES ...)
            (send nil? #additional_status_check_method? !#invalid_status_argument? ...)
          }
        PATTERN

        # @!method invalid_status_argument?(node)
        #   @param [RuboCop::AST::Node] node
        #   @return [Boolean]
        def_node_matcher :invalid_status_argument?, <<~PATTERN
          {
            block_pass forwarded_args forwarded_restarg hash kwargs nil splat
            (begin #invalid_status_argument?)
          }
        PATTERN

        def additional_status_check_method?(method_name)
          Array(cop_config['AdditionalStatusCheckMethods']).include?(method_name.to_s)
        end
      end
    end
  end
end

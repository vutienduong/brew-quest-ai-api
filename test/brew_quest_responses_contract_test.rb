require 'minitest/autorun'
require 'minitest/mock'
require 'httparty'
require_relative '../app/services/ai_service'
require_relative '../app/services/openai_service'

class BrewQuestResponsesContractTest < Minitest::Test
  Response = Struct.new(:ok, :parsed_response, :code) do
    def success? = ok
  end

  def setup
    @key = ENV['OPENAI_API_KEY']
    @model = ENV['OPENAI_MODEL']
    ENV['OPENAI_API_KEY'] = 'fake-test-key'
    ENV.delete('OPENAI_MODEL')
  end

  def teardown
    ENV['OPENAI_API_KEY'] = @key
    ENV['OPENAI_MODEL'] = @model
  end

  def with_response(text, status: 'completed', type: 'output_text')
    result = { 'status' => status, 'output' => [{ 'type' => 'reasoning' }, {
      'type' => 'message', 'role' => 'assistant', 'content' => [
        { 'type' => type, 'text' => text }
      ]
    }] }
    BrewQuestOpenaiClient.stub(:post, -> (path, request) {
      @path = path
      @request = request
      @payload = JSON.parse(request.fetch(:body))
      Response.new(true, result, 200)
    }) { yield AiService.new }
  end

  def test_chat_uses_responses_and_preserves_text_contract
    with_response('Synthetic beer info') do |service|
      assert_equal 'Synthetic beer info', service.generate_chat_response('Synthetic question')
    end
    assert_equal '/responses', @path
    assert_equal 'gpt-6.2-sol', @payload['model']
    assert_equal false, @payload['store']
    assert_equal 30, @request[:timeout]
    refute @payload.key?('temperature')
  end

  def test_incomplete_and_refusal_use_existing_fallback
    with_response('Partial', status: 'incomplete') do |service|
      refute_equal 'Partial', service.generate_chat_response('IPA')
    end
    with_response('Refused', type: 'refusal') do |service|
      refute_equal 'Refused', service.generate_chat_response('IPA')
    end
  end

  def test_no_key_does_not_contact_provider
    ENV.delete('OPENAI_API_KEY')
    BrewQuestOpenaiClient.stub(:post, -> (*) { flunk 'No network expected' }) do
      assert_match(/IPA/, AiService.new.generate_chat_response('IPA'))
    end
  end

  def test_json_mode_is_server_side
    ENV['OPENAI_MODEL'] = 'approved-override'
    with_response('{"recommendations":[]}') do |service|
      assert_equal '{"recommendations":[]}', BrewQuestOpenaiClient.new.complete('Respond in JSON.', 'Synthetic', max_output_tokens: 2000, json: true)
    end
    assert_equal 'approved-override', @payload['model']
    assert_equal 'json_object', @payload.dig('text', 'format', 'type')
    assert_equal 2000, @payload['max_output_tokens']
  end

  def test_flavor_analyzer_uses_same_responses_transport
    beer = Struct.new(:name, :style).new('Synthetic Beer', 'Lager')
    rating = Struct.new(:beer, :rating, :notes).new(beer, 4, 'Synthetic notes')
    with_response('Light and crisp') do
      assert_equal 'Light and crisp', OpenaiService.new.analyze_flavor_preferences([rating])
    end
    assert_equal '/responses', @path
    assert_includes @payload.dig('input', 1, 'content'), 'Synthetic Beer'
  end

  def test_catalogue_allowlist_dedup_and_symbol_keys
    rows = [
      { 'beer_id' => 3, 'ai_score' => 0.8, 'reason' => 'Valid' },
      { 'beer_id' => 3, 'ai_score' => 0.9, 'reason' => 'Duplicate' },
      { 'beer_id' => 9, 'ai_score' => 0.8, 'reason' => 'Invented ID' },
      { 'beer_id' => 4, 'ai_score' => 2, 'reason' => 'Invalid score' }
    ]
    result = AiService.new.send(:parse_recommendation_response, JSON.generate({ 'recommendations' => rows }), [3,4], 5)
    assert_equal [{ beer_id: 3, ai_score: 0.8, reason: 'Valid' }], result
    assert_equal [], AiService.new.send(:parse_recommendation_response, '<not JSON>', [3,4], 5)
  end
end

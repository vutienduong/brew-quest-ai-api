require 'httparty'
require 'json'

class BrewQuestOpenaiClient
  include HTTParty
  base_uri 'https://api.openai.com/v1'

  DEFAULT_MODEL = 'gpt-6.2-sol'.freeze
  PROVIDER_TIMEOUT_SECONDS = 30
  class ProviderError < StandardError; end

  def initialize(api_key: ENV['OPENAI_API_KEY'])
    @api_key = api_key.to_s.strip
    configured_model = ENV['OPENAI_MODEL'].to_s.strip
    @model = configured_model.empty? ? DEFAULT_MODEL : configured_model
    @headers = {
      'Authorization' => "Bearer #{@api_key}",
      'Content-Type' => 'application/json'
    }
  end

  def available?
    !@api_key.empty?
  end

  def complete(system_prompt, prompt, max_output_tokens:, json: false)
    raise ProviderError, 'OpenAI API key is unavailable' unless available?

    payload = {
      model: @model,
      input: [
        { role: 'system', content: system_prompt },
        { role: 'user', content: prompt }
      ],
      reasoning: { effort: 'low' },
      max_output_tokens: max_output_tokens,
      store: false
    }
    payload[:text] = { format: { type: 'json_object' } } if json
    response = provider_response(payload)
    raise ProviderError, "OpenAI request failed (HTTP #{response.code})" unless response.success?

    result = response.parsed_response
    unless result.is_a?(Hash) && result['status'] == 'completed' && result['output'].is_a?(Array)
      raise ProviderError, 'OpenAI response was incomplete or malformed'
    end

    fragments = []
    result['output'].each do |item|
      next unless item.is_a?(Hash) && item['type'] == 'message' && item['role'] == 'assistant'
      next unless item['content'].is_a?(Array)

      item['content'].each do |part|
        next unless part.is_a?(Hash)
        raise ProviderError, 'OpenAI refused the request' if part['type'] == 'refusal'
        fragments << part['text'] if part['type'] == 'output_text' && part['text'].is_a?(String)
      end
    end
    text = fragments.join.strip
    raise ProviderError, 'OpenAI returned no output text' if text.empty?

    text
  end

  private

  def provider_response(payload)
    self.class.post('/responses', {
      headers: @headers,
      body: JSON.generate(payload),
      timeout: PROVIDER_TIMEOUT_SECONDS
    })
  rescue StandardError
    raise ProviderError, 'OpenAI communication failed'
  end

end

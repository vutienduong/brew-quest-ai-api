class Api::V1::ChatMessagesController < ApplicationController
  def index
    @messages = test_current_user.chat_messages
                           .order(message_timestamp: :desc)
                           .limit(20)

    render_success(
      messages: @messages.map { |msg| message_json(msg) }
    )
  end

  def create
    user_message = params[:message]
    
    if user_message.blank?
      return render_error("Message cannot be empty")
    end

    # Generate AI response using enhanced Vietnamese context
    ai_service = AiService.new
    ai_response = ai_service.generate_chat_response(user_message, test_current_user)

    # Save chat message
    chat_message = test_current_user.chat_messages.create!(
      content: user_message,
      ai_response: ai_response,
      message_timestamp: Time.current
    )

    # Award points for using chat
    test_current_user.add_points(10, "BrewChat AI query")

    render_success(
      message: message_json(chat_message)
    )
  rescue => e
    render_error("Failed to process message: #{e.message}")
  end

  private

  # Temporary method for testing when authentication is disabled
  def test_current_user
    @test_current_user ||= User.first || User.create!(
      email: 'test@brewquest.ai',
      password: 'password123',
      username: 'Test User',
      location: 'Hanoi, Vietnam',
      preferences: { favorite_styles: ['IPA', 'Stout'] }
    )
  end

  def generate_mock_response(user_message)
    message_lower = user_message.downcase
    
    case message_lower
    when /vietnam|vietnamese|craft beer/
      "Vietnam has an amazing craft beer scene! Notable breweries include Pasteur Street Brewing (known for their unique ingredients like jasmine and coconut), Heart of Darkness (famous for their IPAs), and Furbrew (great pale ales). The craft beer movement in Vietnam started around 2015 and has grown rapidly, especially in Ho Chi Minh City and Hanoi."
    when /ipa|pale ale|hop/
      "IPAs (India Pale Ales) are characterized by their hoppy bitterness and aromatic qualities. The style originated in England but has been revolutionized by American craft brewers. Vietnamese IPAs often incorporate local ingredients - for example, Pasteur Street's Jasmine IPA uses jasmine flowers for a unique floral note."
    when /stout|porter|dark beer/
      "Stouts and porters are dark, rich beers with flavors of coffee, chocolate, and roasted malt. Irish dry stouts like Guinness are lighter and more bitter, while imperial stouts can be very strong and complex. Some Vietnamese breweries are experimenting with tropical ingredients in their stouts."
    when /lager|light beer/
      "Lagers are crisp, clean beers fermented at cool temperatures. Popular in Vietnam include Bia Hanoi, Saigon Beer, and Tiger. These are perfect for the hot, humid climate and pair well with Vietnamese cuisine like pho, banh mi, and fresh seafood."
    when /food|pairing|eating/
      "Beer and Vietnamese food pairing is an art! Light lagers work great with pho and fresh spring rolls. IPAs complement spicy dishes like bun bo hue. Wheat beers pair nicely with seafood and salads. For rich dishes like banh mi, try a balanced pale ale."
    when /brewing|how.*made/
      "Beer is made from four basic ingredients: water, hops, malt (usually barley), and yeast. The process involves mashing malted grains, boiling with hops, fermenting with yeast, and conditioning. Vietnamese craft brewers often add local ingredients like dragon fruit, coconut, or Vietnamese coffee."
    when /history|origin/
      "Beer history dates back thousands of years! In Vietnam, traditional rice wines were more common until French colonization introduced European beer styles. Modern Vietnamese craft brewing began in the 2010s, combining international techniques with local flavors and ingredients."
    when /temperature|serving/
      "Most beers are best served chilled (38-55°F). In Vietnam's tropical climate, even ales are often served quite cold. Light lagers: 38-40°F, IPAs: 45-50°F, stouts: 50-55°F. Always use clean glassware for the best flavor experience!"
    else
      "That's an interesting question about beer! I'd love to help you learn more. You can ask me about beer styles, Vietnamese craft breweries, brewing processes, food pairings, or anything else beer-related. What specifically interests you about beer?"
    end
  end

  def message_json(message)
    {
      id: message.id,
      content: message.content,
      ai_response: message.ai_response,
      timestamp: message.message_timestamp
    }
  end
end

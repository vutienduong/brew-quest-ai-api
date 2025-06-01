class Api::V1::NotificationsController < ApplicationController
  def index
    @notifications = generate_mock_notifications
    
    render_success(
      notifications: @notifications
    )
  end

  def mark_as_read
    # In a real app, would update notification status in database
    render_success(
      message: "Notification marked as read"
    )
  end

  def enable_push
    # In a real app, would store push subscription
    render_success(
      message: "Push notifications enabled"
    )
  end

  def preferences
    # In a real app, would get user's notification preferences
    preferences = {
      beer_releases: true,
      events: true,
      achievements: true,
      community: true,
      push_enabled: false
    }
    
    render_success(
      preferences: preferences
    )
  end

  def update_preferences
    # In a real app, would update user's notification preferences
    render_success(
      preferences: notification_params,
      message: "Notification preferences updated"
    )
  end

  private

  def generate_mock_notifications
    [
      {
        id: '1',
        type: 'beer_release',
        title: 'New Beer Release: Pasteur Street Passion Fruit Wheat',
        message: 'Pasteur Street Brewing just released a new passion fruit wheat beer. Perfect for summer!',
        timestamp: 2.hours.ago.iso8601,
        read: false,
        action_url: '/beers/16',
        image: '/beer-placeholder.jpg'
      },
      {
        id: '2',
        type: 'event',
        title: 'Craft Beer Festival - Ho Chi Minh City',
        message: 'Vietnam Craft Beer Festival is happening this weekend. 20+ local breweries participating!',
        timestamp: 5.hours.ago.iso8601,
        read: false,
        action_url: '/forum'
      },
      {
        id: '3',
        type: 'achievement',
        title: 'Achievement Unlocked: IPA Explorer',
        message: 'Congratulations! You\'ve rated 10 IPAs and unlocked the IPA Explorer badge.',
        timestamp: 8.hours.ago.iso8601,
        read: true,
        action_url: '/profile'
      },
      {
        id: '4',
        type: 'community',
        title: 'New Discussion: Vietnamese Food Pairings',
        message: 'Join the discussion about pairing Vietnamese dishes with craft beer.',
        timestamp: 12.hours.ago.iso8601,
        read: true,
        action_url: '/forum/6'
      },
      {
        id: '5',
        type: 'beer_release',
        title: 'Heart of Darkness - Limited Edition Release',
        message: 'New limited edition barrel-aged imperial stout now available in District 2 taproom.',
        timestamp: 1.day.ago.iso8601,
        read: true,
        action_url: '/beers/17'
      }
    ]
  end

  def notification_params
    params.permit(:beer_releases, :events, :achievements, :community, :push_enabled)
  end
end 
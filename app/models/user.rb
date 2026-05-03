class User < ApplicationRecord
  belongs_to :company
  has_one :sent_notifications

  has_many :vendor_kyc_docs, foreign_key: :vendor_id
  has_many :vendor_banks, foreign_key: :vendor_id
  has_many :packages, foreign_key: :seller_id
  has_many :user_analytics
  has_many :sent_notifications
  has_many :buyer_offer_activity
  has_many :buyer_requirement_activity
  has_many :vendor_offer_activities
  has_many :vendor_requirement_activities
  has_one :device
  belongs_to :country
  has_one :buyer_notifications_setting
  has_one :vendor_notifications_setting
  has_one :price_notification
  has_many :auto_communication_preferences, dependent: :destroy
  has_many :users_bids
  has_many :requirements
  has_many :emails, foreign_key: :sender_id

  scope :otp_generated, -> { where(otp_status: 'success') }
  scope :is_bidder, -> {where(is_bidder: true)}

  def is_facilitator_buyer?
    confirmed_invitees = FacilitatorBuyer.find_by(facilitator_company_id: company_id, is_confirmed: "confirmed")
    # cro = CompanyReferralOption.find_by(id: company_id, facilitator_allowed: 1)
    if confirmed_invitees
      true
    else
      false
    end
  end

  def self.not_on_whatsapp_buyers
    users = User.joins(:company).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive', whatsapp: false})
    return users
  end

  def self.not_on_whatsapp_vendors
    users = User.joins(:company).where(companies: {bussiness_type: 'export'}, users: {rating: 'positive', whatsapp: false})
    return users
  end

  def self.buyers_brought_on_the_app
    users = User.distinct.select('users.id as user_id,users.*').joins(:company, :users_bids).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive'}).where.not(users: {last_logged_in: nil})
    return users
  end

  def notifications_setting
    if is_a_buyer?
      buyer_notifications_setting
    elsif is_a_vendor?
      vendor_notifications_setting
    end
  end

  def kyc_not_uploaded
    begin
      if VendorKycDoc.where(company_id: company.id).size > 0
        false
      else
        true
      end
    rescue Exception => e
      false
    end
  end

  def bank_not_uploaded
    begin
      if VendorBank.where(company_id: company.id).size > 0
        false
      else
        true
      end
    rescue Exception => e
      false
    end
  end

  def not_posted_offer_in_last_thirty_days
    self.packages.where(Package.arel_table[:created].gt(Time.now-30.days))
  end

  def not_posted_offer_in_last_seven_days
    self.packages.where(Package.arel_table[:created].gt(Time.now-7.days))
  end

  def no_activity_in_last_five_days
    self.user_analytics.where(UserAnalytic.arel_table[:access_time].gt((Time.now-5.days).to_i))
  end

  def self.buyer_generated_otp_but_not_set_passcode
    joins(:company).where(companies: {bussiness_type: 'import'}, users: {pass_code: nil, otp_status: 'success', rating: 'positive'})
  end

  def self.buyer_not_generated_otp_but_available_in_the_system
    joins(:company).where(companies: {bussiness_type: 'import'}, users: {otp_status: nil, rating: 'positive'})
  end

  def self.buyer_not_using_latest_app_version
    app_build_version = AppBuildVersion.first
    buyer_app_versions = [app_build_version.buyer_android_version, app_build_version.buyer_iOs_version]
    joins(:company, :device).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive'}).where.not(devices: {app_version_installed: buyer_app_versions}).or(User.joins(:company, :device).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive'}).where(devices: {app_version_installed: nil}))
  end

  def self.buyer_not_using_latest_app_version_buyers_list(buyer_ids)
    app_build_version = AppBuildVersion.first
    buyer_app_versions = [app_build_version.buyer_android_version, app_build_version.buyer_iOs_version]
    joins(:company, :device).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive', id: buyer_ids}).where.not(devices: {app_version_installed: buyer_app_versions}).or(User.joins(:company, :device).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive'}).where(devices: {app_version_installed: nil}))
  end

  def self.buyer_generated_otp_set_passcode_not_logged_in
    users = joins(:company).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive', otp_status: 'success', last_logged_in: nil}).where.not(users: {pass_code: nil})

    return users
  end

  def buyer_ports
    company ? company.buyer_ports : []
  end

  def buyer_port_ids
    buyer_ports.map {|b| b.port_id}
  end

  def buyer_port_names
    buyer_ports = Port.where(id: buyer_port_ids)
    buyer_ports.map {|p| p.name}
  end

  def vendor_ports
    company ? company.vendor_countryports : []
  end

  def vendor_port_ids
    vendor_ports.map {|b| b.ports}
  end

  def vendor_port_names
    vendor_ports = Port.where(id: vendor_port_ids)
    vendor_ports.map {|p| p.name}
  end

  def users_preferences_main_categories
    # company ? company.try(:users_preferences) : []
    Preference.joins(:users_preferences).where(users_preferences: {company_id: company.id}, preferences: {parent_id: 0})
  end

  def vendor_preferences_main_categories
    # company ? company.try(:users_preferences) : []
    Preference.joins(:vendor_preferences).where(vendor_preferences: {company_id: company.id}, preferences: {parent_id: 0})
  end

  def users_preferences_all_sub_categories
    # company ? company.try(:users_preferences) : []
    Preference.joins(:users_preferences).where(users_preferences: {company_id: company.id}).where.not(preferences: {parent_id: 0})
  end

  def vendor_preferences_all_sub_categories
    # company ? company.try(:users_preferences) : []
    Preference.joins(:vendor_preferences).where(vendor_preferences: {company_id: company.id}).where.not(preferences: {parent_id: 0})
  end

  def buyer_preferences_sub_categories
    sub_categories = []
    users_preferences.each do |up|
      if up.preference.parent_id != 0
        sub_categories << up.preference.name
      end
    end

    return sub_categories.uniq
  end

  def vendor_preferences_sub_categories
    sub_categories = []
    vendor_preferences.each do |up|
      if up.preference.parent_id != 0
        sub_categories << up.preference.name
      end
    end

    return sub_categories.uniq
  end

  def users_preferences
    p = company ? company.try(:users_preferences) : []

    return (p ? p : [])
  end

  def vendor_preferences
    p = company ? company.try(:vendor_preferences) : []

    return (p ? p : [])
  end

  def buyer_preference_ids
    preference_ids = UsersPreference.where(id: users_preferences.map {|p| p.id}).map {|p| p.preference_id}
  end

  # Returns only positive buyers
  def self.buyers
    User.joins(:company).where(companies: {bussiness_type: 'import', raiting: 'positive'}, users: {rating: 'positive'})
  end

  # Returns only positive vendors
  def self.vendors
    User.joins(:company).where(companies: {bussiness_type: 'export', raiting: 'positive'}, users: {rating: 'positive'})
  end

  # Returns only positive activated buyers
  def self.activated_buyers
    users = User.joins(:company).where(companies: {bussiness_type: 'import', raiting: 'positive'}, users: {rating: 'positive'}).where.not(users: {last_logged_in: nil})

    return users
  end

  # Returns only positive activated buyers
  def self.activated_bidder_buyers
    users = User.joins(:company).where(companies: {bussiness_type: 'import', raiting: 'positive'}, users: {rating: 'positive', is_bidder: true}).where.not(users: {last_logged_in: nil})

    return users
  end

  # Returns only positive activated buyers
  def self.activated_non_bidder_buyers
    users = User.joins(:company).where(companies: {bussiness_type: 'import', raiting: 'positive'}, users: {rating: 'positive', is_bidder: false}).where.not(users: {last_logged_in: nil})

    return users
  end

  # Returns only positive activated vendors
  def self.activated_vendors
    users = User.joins(:company).where(companies: {bussiness_type: 'export', raiting: 'positive'}, users: {rating: 'positive'}).where.not(users: {last_logged_in: nil})

    return users
  end

  # Returns only positive activated buyers
  # def self.activated_bidder_buyers
  #   users = User.joins(:company).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive', is_bidder: true}).where.not(users: {last_logged_in: nil})
  #
  #   return users
  # end

  # Returns only positive activated vendors
  def self.activated_bidder_vendors
    users = User.joins(:company).includes(:user_analytics).where(companies: {bussiness_type: 'export', raiting: 'positive'}, users: {rating: 'positive', is_bidder: true}).where.not(users: {last_logged_in: nil})

    return users
  end

  # Returns only positive buyers
  def is_a_buyer?
    if self.company && (self.company.bussiness_type == 'import') && (self.rating == 'positive')
      true
    else
      false
    end
  end

  def is_a_vendor?
    if self.company && (self.company.bussiness_type == 'export') && (self.rating == 'positive')
      true
    else
      false
    end
  end

  # For buyer only
  def user_available_bids
    Bid.joins(:bid_port_prices, :preference).where(
      prefference_id: (buyer_preference_ids),
      bid_port_prices: {port_id: buyer_port_ids}
    ).where(is_sold: false).where(Bid.arel_table[:bid_end_on].gt(Time.now)).select("bids.*, preferences.name as preference_name")
  end

  # For buyer only
  def user_available_bids_last_week
    Bid.joins(:bid_port_prices, :preference).where(
      prefference_id: (buyer_preference_ids),
      bid_port_prices: {port_id: buyer_port_ids}
    ).where(Bid.arel_table[:bid_start_on].gt((Date.today - 7.days).beginning_of_day)).where(Bid.arel_table[:bid_end_on].gt((Date.today - 7.days).beginning_of_day)).select("bids.*, preferences.name as preference_name")
  end

  def send_push_now(msg, notification_type="generic")
    if self.is_a_buyer?
      if device.try(:os) == 'ios'
        if Rails.env == "development"
          n = Rpush::Apns2::Notification.new
          n.app = Rpush::Apns2::App.find_by_name("ios_app_buyer_development")
          n.device_token = device.device_token
          n.alert = msg
          n.data = {others: { message: msg, notification_type: notification_type, entity_id: "0" }}
          n.save!
        else
          n = Rpush::Apns2::Notification.new
          n.app = Rpush::Apns2::App.find_by_name("ios_app_buyer")
          n.device_token = device.device_token
          n.alert = msg
          n.data = {others: { message: msg, notification_type: notification_type, entity_id: "0" }}
          n.save!
        end
      elsif device.try(:os) == 'android'
        data = {title: msg, message: msg, notification_type: notification_type}
        notification = { body: msg, title: msg }

        n = Rpush::Fcm::Notification.new
        n.app = Rpush::Fcm::App.find_by_name("android_app_buyer")
        n.device_token = device.device_token
        n.data = data.transform_values(&:to_s)
        n.save!
      end
    elsif self.is_a_vendor?
      if device.try(:os) == 'ios'
        if Rails.env == "development"
          n = Rpush::Apns2::Notification.new
          n.app = Rpush::Apns2::App.find_by_name("ios_app_vendor_development")
          n.device_token = device.device_token
          n.alert = msg
          n.data = {others: { message: msg, notification_type: notification_type, entity_id: "0" }}
          n.save!
        else
          n = Rpush::Apns2::Notification.new
          n.app = Rpush::Apns2::App.find_by_name("ios_app_vendor")
          n.device_token = device.device_token
          n.alert = msg
          n.data = {others: { message: msg, notification_type: notification_type, entity_id: "0" }}
          n.save!
        end
      elsif device.try(:os) == 'android'
        data = {title: msg, message: msg, notification_type: notification_type}
        notification = { body: msg, title: msg }

        n = Rpush::Fcm::Notification.new
        n.app = Rpush::Fcm::App.find_by_name("android_app_vendor")
        n.device_token = device.device_token
        n.data = data.transform_values(&:to_s)
        n.save!
      end
    end
  end

  def send_push(msg, communication_content)
    communication_identifier = communication_content.communication_identifier
    notification_time = communication_content.notification_time
    send_with_other = communication_content.send_with_other
    allow_multiple_notification = communication_content.allow_multiple_notification

    if device
      NotificationPush.deliver(self, msg, device.os, device.device_token, communication_identifier, notification_time, send_with_other, allow_multiple_notification)
    end
  end

  def populate_auto_communication_preferences
    user_type = if is_a_buyer?
                  "buyer"
                elsif is_a_vendor?
                  "vendor"
                else
                  return
                end

    ActiveRecord::Base.connection.execute(<<-SQL.squish)
      INSERT INTO auto_communication_preferences (user_id, active, communication_identifier, communication_type, user_type, created_at, updated_at)
      SELECT #{id}, 1, acc.communication_identifier, UPPER(acc.communication_type), acc.user_type, NOW(), NOW()
      FROM auto_communication_contents acc
      WHERE acc.user_type = '#{user_type}'
        AND NOT EXISTS (
          SELECT 1 FROM auto_communication_preferences acp
          WHERE acp.user_id = #{id}
            AND acp.communication_identifier = acc.communication_identifier
            AND acp.communication_type = UPPER(acc.communication_type)
            AND acp.user_type = acc.user_type
        )
    SQL
  end

end

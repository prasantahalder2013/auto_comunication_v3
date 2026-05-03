class DiwaliEmail
  def self.perform
    puts "performing Diwali Email job."

    # Send to all buyers
    buyers = User.buyers
    buyers.each do |user|
      notifications_setting = user.notifications_setting
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 0
      dynamic_vars = {"name" => user.name}

      if company_type == "import" # for buyer
        EmailHelper.construct_conditional_email("DiwaliEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
      end
    end

    # Send to all vendors
    vendors = User.vendors
    vendors.each do |user|
      notifications_setting = user.notifications_setting
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 0
      dynamic_vars = {"name" => user.name}

      if company_type == "export" # for vendor
        EmailHelper.construct_conditional_email("DiwaliEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
      end
    end
  end

  def self.buyer
    users = User.buyers

    users.each do |user|
      notifications_setting = user.notifications_setting
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 0
      dynamic_vars = {"name" => user.name}

      if company_type == "import" # for buyer
        EmailHelper.construct_conditional_email("DiwaliEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
      end
    end
  end

  def self.vendor
    users = User.vendors

    users.each do |user|
      notifications_setting = user.notifications_setting
      user_company = user.company
      company_type = user_company.try(:bussiness_type)
      count_threshold = 0
      dynamic_vars = {"name" => user.name}

      if company_type == "export" # for vendor
        EmailHelper.construct_conditional_email("DiwaliEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
      end
    end
  end
end

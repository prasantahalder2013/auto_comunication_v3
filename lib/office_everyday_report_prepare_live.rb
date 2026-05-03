class OfficeEverydayReportPrepareLive
  def initialize 
    @start_of_this_month_long_format = DateTime.now.beginning_of_month
    @start_of_today_long_format = Date.today.beginning_of_day
    @end_of_today_long_format = Date.today.end_of_day
    @start_of_this_month = DateTime.now.beginning_of_month #.strftime("%s")
    @start_of_today = Date.today.beginning_of_day #.strftime("%s")
    @end_of_today = Date.today.end_of_day #.strftime("%s")
    @start_of_yesterday = Date.yesterday.beginning_of_day #.strftime("%s")
    @end_of_yesterday = Date.yesterday.end_of_day #.strftime("%s")    
    @start_of_two_months_back = (Date.today-2.month) #.strftime("%s") 
  end  


  # Number of Buyers not on whatsapp
  def number_of_buyers_not_on_whatsapp
    puts "Executing and populating not_on_whatsapp_buyers"
    resp = User.not_on_whatsapp_buyers.size
    
    return resp
  end
  
  # Number of Buyers not on whatsapp
  def number_of_buyers_not_on_whatsapp_data
    puts "Executing and populating not_on_whatsapp_buyers"
    resp = User.joins(:company, :country).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder,users.last_logged_in as last_viewed_date').not_on_whatsapp_buyers
    
    return format_output(resp)
  end

  # Number of Vendors not on whatsapp
  def number_of_vendors_not_on_whatsapp
    puts "Executing and populating not_on_whatsapp_vendors"
    resp = User.not_on_whatsapp_vendors.size
    
    return resp
  end
  
  # Number of Vendors not on whatsapp
  def number_of_vendors_not_on_whatsapp_data
    puts "Executing and populating not_on_whatsapp_vendors"
    resp = User.joins(:company, :country).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder,users.last_logged_in as last_viewed_date').not_on_whatsapp_vendors
    
    return format_output(resp)
  end

  
  # Number of Registered & Logged in Buyers
  def number_of_registered_logged_in_buyers
    puts "Executing and populating number_of_registered_logged_in_buyers"
    resp = User.activated_buyers.size
    
    return resp
  end
  
  # Number of Registered & Logged in Buyers data
  def number_of_registered_logged_in_buyers_data
    puts "Executing and populating number_of_registered_logged_in_buyers_data"
    resp = User.joins(:company, :country).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder,users.last_logged_in as last_viewed_date').activated_buyers
    
    return format_output(resp)
  end
  
  # Number of Registered & Logged in Bidder Buyers available on App
  def number_of_registered_logged_in_bidder_buyers
    puts "Executing and populating number_of_registered_logged_in_bidder_buyers"
    resp = User.activated_bidder_buyers.size
    
    return resp    
  end
  
  # Number of Registered & Logged in Bidder Buyers available on App
  def number_of_registered_logged_in_bidder_buyers_data
    puts "Executing and populating number_of_registered_logged_in_bidder_buyers_data"
    resp = User.joins(:company, :country).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder').activated_bidder_buyers
    
    return format_output(resp)
  end
  
  # Number of Registered & Logged in Team Member Buyers available on App
  def number_of_registered_logged_in_non_bidder_buyers
    puts "Executing and populating number_of_registered_logged_in_non_bidder_buyers"
    resp = User.activated_non_bidder_buyers.size
    
    return resp    
  end
  
  # Number of Registered & Logged in Team Member Buyers available on App
  def number_of_registered_logged_in_non_bidder_buyers_data
    puts "Executing and populating number_of_registered_logged_in_non_bidder_buyers_data"
    resp = User.joins(:company, :country).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,users.city as city_name,countries.name as country_name,users.is_bidder').activated_non_bidder_buyers
    
    return format_output(resp)
  end
  
  # Number of Buyer companies got Registered
  def number_of_buyer_companies_got_registered
    puts "Executing and populating number_of_buyer_companies_got_registered"
    resp = Company.joins(:country, :users).group('companies.id').positive_buyer_companies.length
    
    return resp    
  end
  
  # Number of Buyer companies got Registered
  def number_of_buyer_companies_got_registered_data
    puts "Executing and populating number_of_buyer_companies_got_registered_data"
    resp = Company.joins(:country, :users).positive_buyer_companies
    .select('companies.id,companies.name,companies.city,countries.name as country_name, users.name as bidder_name')
    
    return format_output(resp)
  end
  
  # Number of Buyer companies got Registered
  def number_of_buyer_companies_got_registered_with_user_logged_in
    puts "Executing and populating number_of_buyer_companies_got_registered"
    resp = Company.joins(:country, :users).where.not(users: {last_logged_in: nil}).group('companies.id').positive_buyer_companies.length
    
    return resp    
  end
  
  # Number of Buyer companies got Registered
  def number_of_buyer_companies_got_registered_with_user_logged_in_data
    puts "Executing and populating number_of_buyer_companies_got_registered_data"
    resp = Company.joins(:country, :users).where.not(users: {last_logged_in: nil}).group('companies.id').positive_buyer_companies.select('companies.id,companies.name,companies.city,countries.name as country_name, users.name as bidder_name')
    
    return format_output(resp)
  end
  
  # Number of Buyer companies got Registered
  def number_of_buyer_companies_got_registered_with_user_not_logged_in
    puts "Executing and populating number_of_buyer_companies_got_registered"
    resp = Company.joins(:country, :users).where.not(companies: {id: (Company.joins(:country, :users).where.not(users: {last_logged_in: nil}).group('companies.id').positive_buyer_companies.select('companies.id'))}).group('companies.id').positive_buyer_companies.length    
    
    return resp   
  end
  
  # Number of Buyer companies got Registered
  def number_of_buyer_companies_got_registered_with_user_not_logged_in_data
    puts "Executing and populating number_of_buyer_companies_got_registered_data"
    resp = Company.joins(:country, :users).where.not(companies: {id: (Company.joins(:country, :users).where.not(users: {last_logged_in: nil}).group('companies.id').positive_buyer_companies.select('companies.id'))}).group('companies.id').positive_buyer_companies.select('companies.id,companies.name,companies.city,countries.name as country_name, users.name as bidder_name')    
        
    return format_output(resp)
  end
  
  # Number of Buyer companies got Registered
  def number_of_buyer_companies_got_registered_no_user_available
    puts "Executing and populating number_of_buyer_companies_got_registered"
    resp = Company.joins(:country).left_joins(:users).where(users: {id: nil} ).group('companies.id').positive_buyer_companies.length
    
    return resp    
  end
  
  # Number of Buyer companies got Registered
  def number_of_buyer_companies_got_registered_no_user_available_data
    puts "Executing and populating number_of_buyer_companies_got_registered_data"
    resp = Company.joins(:country).left_joins(:users).where(users: {id: nil} ).group('companies.id').positive_buyer_companies
    .select('companies.id,companies.name,companies.raiting,companies.city,countries.name as country_name, users.name as bidder_name')
    
    return format_output(resp)
  end
  
  # Number of Buyer companies who has KYC uploaded & approved
  def number_of_buyer_companies_kyc_approved
    puts "Executing and populating number_of_buyer_companies_kyc_approved"
    resp = BusinessReadyBuyerCompanyReport.where(kyc_approved: true).all.size
    
    return resp    
  end
  
  # Number of Buyer companies who has KYC uploaded & approved
  def number_of_buyer_companies_kyc_approved_data
    puts "Executing and populating number_of_buyer_companies_kyc_approved_data"
    resp = BusinessReadyBuyerCompanyReport.where(kyc_approved: true).all
    
    return format_output(resp)
  end
  
  # Number of Buyer companies who has Bank Details uploaded & approved
  def number_of_buyer_companies_bank_details_approved
    puts "Executing and populating number_of_buyer_companies_bank_details_approved"
    resp = BusinessReadyBuyerCompanyReport.where(bank_approved: true).all.size
    
    return resp   
  end
  
  # Number of Buyer companies who has Bank Details uploaded & approved
  def number_of_buyer_companies_bank_details_approved_data
    puts "Executing and populating number_of_buyer_companies_bank_details_approved_data"
    resp = BusinessReadyBuyerCompanyReport.where(bank_approved: true).all
    
    return format_output(resp)
  end
  
  # Number of Buyer companies who are business ready
  def number_of_buyer_companies_business_ready
    puts "Executing and populating number_of_buyer_companies_business_ready"
    resp = BusinessReadyBuyerCompanyReport.where(bank_approved: true, kyc_approved: true).all.size
    
    return resp   
  end  
  
  # Number of Buyer companies who are business ready
  def number_of_buyer_companies_business_ready_data
    puts "Executing and populating number_of_buyer_companies_business_ready_data"
    resp = BusinessReadyBuyerCompanyReport.where(bank_approved: true, kyc_approved: true).all
    
    return format_output(resp)
  end  
  
  # Number of Buyers generated OTP but not set passcode.
  def number_of_buyer_generated_otp_but_not_set_passcode
    puts "Executing and populating number_of_buyer_generated_otp_but_not_set_passcode"
    resp = User.buyer_generated_otp_but_not_set_passcode.size
    
    return resp   
  end 
  
  # Number of Buyers generated OTP but not set passcode.
  def number_of_buyer_generated_otp_but_not_set_passcode_data
    puts "Executing and populating number_of_buyer_generated_otp_but_not_set_passcode_data"
    resp = User.joins(:company, :country).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,users.city as city_name,countries.name as country_name,users.is_bidder').buyer_generated_otp_but_not_set_passcode
    
    return format_output(resp)
  end 
  
  # Number of Buyers generated OTP set passcode but never logged in.
  def number_of_buyer_generated_otp_set_passcode_not_logged_in
    puts "Executing and populating number_of_buyer_generated_otp_set_passcode_not_logged_in"
    resp = User.buyer_generated_otp_set_passcode_not_logged_in.size
    
    return resp   
  end 
  
  # Number of Buyers generated OTP set passcode but never logged in.
  def number_of_buyer_generated_otp_set_passcode_not_logged_in_data
    puts "Executing and populating number_of_buyer_generated_otp_set_passcode_not_logged_in_data"
    resp = User.joins(:company, :country).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder').buyer_generated_otp_set_passcode_not_logged_in
    
    return format_output(resp)
  end 
  
  # Number of Unregistered Buyers, not generated OTP but available in the system.
  def number_of_buyer_not_generated_otp_but_available_in_the_system
    puts "Executing and populating number_of_buyer_not_generated_otp_but_available_in_the_system"
    resp = User.buyer_not_generated_otp_but_available_in_the_system.size
    
    return resp   
  end 
  
  # Number of Unregistered Buyers, not generated OTP but available in the system.
  def number_of_buyer_not_generated_otp_but_available_in_the_system_data
    puts "Executing and populating number_of_buyer_not_generated_otp_but_available_in_the_system_data"
    resp = User.joins(:company, :country).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder').buyer_not_generated_otp_but_available_in_the_system
    
    return format_output(resp)
  end
  
  # Number of Registered & logged in Buyers who are not on latest version of App
  def number_of_buyer_not_using_latest_app_version
    puts "Executing and populating number_of_buyer_not_using_latest_app_version"
    resp = User.buyer_not_using_latest_app_version.size
    
    return resp       
  end
  
  # Number of Registered & logged in Buyers who are not on latest version of App
  def number_of_buyer_not_using_latest_app_version_data
    puts "Executing and populating number_of_buyer_not_using_latest_app_version_data"
    resp = User.joins(:company, :country).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder').buyer_not_using_latest_app_version
    
    return format_output(resp)
  end
  
  # Number of Buyer companies who have bought on app Till Date
  def number_of_buyer_companies_who_have_bought_on_app
    puts "Executing and populating number_of_buyer_companies_who_have_bought_on_app"
    resp = Company.buyer_companies_who_have_bought_on_app.length
    
    return resp       
  end  
  
  # Number of Buyer companies who have bought on app Till Date
  def number_of_buyer_companies_who_have_bought_on_app_data
    puts "Executing and populating number_of_buyer_companies_who_have_bought_on_app_data"
    resp = Company.group('companies.id').joins(:country, :users).buyer_companies_who_have_bought_on_app.select('companies.id,companies.name,companies.city,countries.name as country_name, users.name as bidder_name,DATE_FORMAT(transactions.created, "%d %M, %Y") as first_brought_on').where(users: {is_bidder: true})
    
    return format_output(resp)
  end  
  
  def buyer_not_seen_app_last_two_months
    puts "Executing and populating buyer_not_seen_app_last_two_months"    
    @buyer_ids = User.activated_buyers.map {|b| b.id}
    buyers_visited = User.where(id: @buyer_ids, last_logged_in: (@start_of_two_months_back..@end_of_today))
    buyer_visited_id = (buyers_visited.map {|b| b.id}).uniq
    buyers_not_visited_ids = (@buyer_ids - buyer_visited_id)
    buyers = User.includes(:company).where(id: buyers_not_visited_ids, is_bidder: true)
    
    buyers_arr = buyers.map {|b| "#{b.name} | #{b.company.try(:name)} | (#{b.phone})"}
    
    return buyers_arr.size
  end
  
  def buyer_not_seen_app_last_two_months_data
    puts "Executing and populating buyer_not_seen_app_last_two_months_data"    
    @buyer_ids = User.activated_buyers.map {|b| b.id}
    buyers_visited = User.where(id: @buyer_ids, last_logged_in: (@start_of_two_months_back..@end_of_today))
    buyer_visited_id = (buyers_visited.map {|b| b.id}).uniq
    buyers_not_visited_ids = (@buyer_ids - buyer_visited_id)
    buyers = User.joins(:company, :country).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder,users.last_logged_in as last_viewed_date').where(id: buyers_not_visited_ids, is_bidder: true)
    
    return format_output(buyers)
  end

  # -------------------------------------------------------
  # Current day Activity (12AM to till current time IST)
  # -------------------------------------------------------
  # Number of Buyers who Visited App
  def till_time_today_no_of_buyer_visited
    puts "Executing and populating till_time_today_no_of_buyer_visited"

    no_of_buyer_visited = User.activated_bidder_buyers.where(last_logged_in: (@start_of_today..@end_of_today))
    
    return no_of_buyer_visited.size
  end
  
  def till_time_today_no_of_buyer_visited_data
    puts "Executing and populating till_time_today_no_of_buyer_visited_data"

    no_of_buyer_visited = User.joins(:company, :country).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder').activated_bidder_buyers.where(last_logged_in: (@start_of_today..@end_of_today))
    
    return format_output(no_of_buyer_visited)
  end
  
  # Number of Buyers who bought on App
  def till_time_today_no_of_buyer_brought_on_app
    puts "Executing and populating till_time_today_no_of_buyer_brought_on_app"
    
    buyer_brought = UsersBid.where("created > ? AND created < ?", @start_of_today_long_format, @end_of_today_long_format).where(status: 'won').group('users_bids.user_id').length
    
    return buyer_brought 
  end
  
  # Number of Buyers who bought on App
  def till_time_today_no_of_buyer_brought_on_app_data
    puts "Executing and populating till_time_today_no_of_buyer_brought_on_app_data"
    
    buyer_brought = UsersBid.where("created > ? AND created < ?", @start_of_today_long_format, @end_of_today_long_format).where(status: 'won')
    buyers = User.joins(:company, :country).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder').where(id: (buyer_brought.map {|u| u.user_id}), is_bidder: true).group('users.id')
    
    return format_output(buyers)
  end
  
  # Total Quantity bought on App
  def till_time_today_total_quantity_brought_on_app
    puts "Executing and populating till_time_today_total_quantity_brought_on_app"
    
    buyer_brought = UsersBid.where("created > ? AND created < ?", @start_of_today_long_format, @end_of_today_long_format).where(status: 'won')
    total_in_mt = buyer_brought.map {|b| b.bid_quantity}
    
    return total_in_mt.sum    
  end
  
  # Total Quantity bought on App
  def till_time_today_total_quantity_brought_on_app_data
    puts "Executing and populating till_time_today_total_quantity_brought_on_app_data"
    
    buyers = User.joins(:users_bids, :company, :country)
    .select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder,users_bids.bid_quantity as bid_quantity')
    .where("users_bids.created > ? AND users_bids.created < ?", @start_of_today_long_format, @end_of_today_long_format)
    .where(users: {is_bidder: true}, users_bids: {status: 'won'})
    
    return format_output(buyers)
  end
  
  # Number of Buyers who posted requirements on App
  def till_time_today_no_of_buyer_posted_requirement
    puts "Executing and populating till_time_today_no_of_buyer_posted_requirement_data"
    
    buyer_posted_requirements = Requirement.where("created > ? AND created < ?", @start_of_today_long_format, @end_of_today_long_format).group(:user_id)
    
    return buyer_posted_requirements.length
  end
  
  # Number of Buyers who posted requirements on App
  def till_time_today_no_of_buyer_posted_requirement_data
    puts "Executing and populating till_time_today_no_of_buyer_posted_requirement_data"
    
    buyers = User.joins(:requirements, :company, :country)
    .select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder,COUNT(requirements.price_type) as total_requirements')
    .where("requirements.created > ? AND requirements.created < ?", @start_of_today_long_format, @end_of_today_long_format)
    .where(users: {is_bidder: true})
    .group('users.id')
    
    return format_output(buyers)
  end
  
  # Total number of requirements posted on App
  def till_time_today_total_no_requirement
    puts "Executing and populating till_time_today_total_no_requirement"
    
    buyer_posted_requirements = Requirement.where("created > ? AND created < ?", @start_of_today_long_format, @end_of_today_long_format).size
    
    return buyer_posted_requirements
  end
  
  # Total number of requirements posted on App
  def till_time_today_total_no_requirement_data
    puts "Executing and populating till_time_today_total_no_requirement_data"
    
    buyers = User.joins(:requirements, :company, :country)
    .select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder,SUM(requirements.quantity) as requirements_quantity_in_mt')
    .where("requirements.created > ? AND requirements.created < ?", @start_of_today_long_format, @end_of_today_long_format)
    .where(users: {is_bidder: true})
    .group('users.id')
    
    return format_output(buyers)
  end
  
  # Total number of Buyers who sent inapp mail
  def till_time_today_buyers_who_sent_inapp_mail
    puts "Executing and populating till_time_today_buyers_who_sent_inapp_mail"
    
    resp = User.joins(:emails, :company, :country)
    .select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder,COUNT(emails.id) as total_email')
    .where("emails.created > ? AND emails.created < ?", @start_of_today_long_format, @end_of_today_long_format)
    .where(companies: {bussiness_type: 'import'})
    .group('users.id').to_a.size
    
    return resp
  end
  
  # Total number of Buyers who sent inapp mail
  def till_time_today_buyers_who_sent_inapp_mail_data
    puts "Executing and populating till_time_today_buyers_who_sent_inapp_mail_data"
    
    buyers = User.joins(:emails, :company, :country)
    .select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder,COUNT(emails.id) as total_email')
    .where("emails.created > ? AND emails.created < ?", @start_of_today_long_format, @end_of_today_long_format)
    .where(companies: {bussiness_type: 'import'})
    .group('users.id')
        
    return format_output(buyers)
  end
  
  # -------------------------------------------------------
  # Starting of current month to till current time IST
  # -------------------------------------------------------
  
  # Total Quantity bought on App  - Monthly Till date
  def this_month_total_quantity_bought_on_app
    puts "Executing and populating this_month_total_quantity_bought_on_app"
    buyer_brought = User.joins(:company, :country).joins(users_bids: {bid_transaction: :sales_contract}).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder,sum(users_bids.bid_quantity) as quantity_bought')
    .where("users_bids.created > ? AND users_bids.created < ?", @start_of_this_month_long_format, @end_of_today_long_format)
    .where(users: {is_bidder: true}, users_bids: {status: 'won'}).where.not(sales_contracts: {approve: '2'})
    .group('users.id')
    total_in_mt = buyer_brought.map {|b| b.quantity_bought.try(:to_i)}
    
    return total_in_mt.sum    
  end
    
  # Total Quantity bought on App  - Monthly Till date
  def this_month_total_quantity_bought_on_app_data
    puts "Executing and populating this_month_total_quantity_bought_on_app_data"
    buyers = User.joins(:company, :country).joins(users_bids: {bid_transaction: :sales_contract}).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder,sum(users_bids.bid_quantity) as quantity_bought')
    .where("users_bids.created > ? AND users_bids.created < ?", @start_of_this_month_long_format, @end_of_today_long_format)
    .where(users: {is_bidder: true}, users_bids: {status: 'won'}).where.not(sales_contracts: {approve: '2'})
    .group('users.id')
    
    return format_output(buyers)
  end
  
  # Total Number of Customer who bought on App - Monthly Till date
  def this_month_total_number_of_customer_who_bought_on_app
    puts "Executing and populating this_month_total_number_of_customer_who_bought_on_app"
    buyer_brought = UsersBid.joins(bid_transaction: :sales_contract).where("users_bids.created > ? AND users_bids.created < ?", @start_of_this_month_long_format, @end_of_today_long_format).where.not(sales_contracts: {approve: '2'}).where(status: 'won').group('users_bids.user_id').length
    
    return buyer_brought 
  end
  
  def this_month_total_number_of_customer_who_bought_on_app_data
    puts "Executing and populating this_month_total_number_of_customer_who_bought_on_app_data"
    
    buyer_brought = UsersBid.where("users_bids.created > ? AND users_bids.created < ?", @start_of_this_month_long_format, @end_of_today_long_format).where(status: 'won')
    buyers = User.joins(:company, :country).joins(users_bids: {bid_transaction: :sales_contract}).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder').where(id: (buyer_brought.map {|u| u.user_id}), is_bidder: true).where.not(sales_contracts: {approve: '2'}).group('users_bids.user_id')
    return format_output(buyers)
  end
  
  def auto_communication_report_today
    return nil
  end
  
  def auto_communication_report_today_data
    auto_comm = []
    res = UserTimezoneCommunication.where(created_at: (@start_of_today..@end_of_today))
    .group("communication_identifier, business_type")
    .select("communication_identifier,communication_type,business_type,count(id) as count,sum(sent) as sent_as_on") 
    
    res.each do |r|
      auto_comm << {
        communication_identifier: r.communication_identifier,
        communication_type: ((r.communication_type == "PUSH") ? "Notification" : r.communication_type),
        business_type: ((r.business_type == "import") ? "buyer" : "vendor"),
        count: r.count,
        sent_as_on: r.sent_as_on
      }
    end   
    
    return auto_comm
  end
  
  def auto_communication_report_yesterday
    return nil
  end
  
  def auto_communication_report_yesterday_data
    auto_comm = []
    res = UserTimezoneCommunication.where(created_at: (@start_of_yesterday..@end_of_yesterday))
    .group("communication_identifier, business_type")
    .select("communication_identifier,communication_type,business_type,count(id) as count,sum(sent) as sent_as_on") 
    
    res.each do |r|
      auto_comm << {
        communication_identifier: r.communication_identifier,
        communication_type: ((r.communication_type == "PUSH") ? "Notification" : r.communication_type),
        business_type: ((r.business_type == "import") ? "buyer" : "vendor"),
        count: r.count,
        sent_as_on: r.sent_as_on
      }
    end   
    
    return auto_comm
  end
  
  def buyer_registered_in_last_seven_days
    @start_of_days = (Date.today - 7.days).to_datetime
    @end_of_days = Date.today.beginning_of_day.to_datetime
    
    user_registered = User.joins(:company, :country).buyers.where.not(pass_code: nil).where(active_status: 'active', created: (@start_of_days..@end_of_days))
    
    return user_registered.size
  end
  
  def buyer_registered_in_last_seven_days_data
    auto_comm = []
    @start_of_days = (Date.today - 7.days).to_datetime
    @end_of_days = Date.today.beginning_of_day.to_datetime
    
    user_registered = User.joins(:company, :country).buyers.where.not(pass_code: nil).where(active_status: 'active', created: (@start_of_days..@end_of_days)).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder')
    
    return format_output(user_registered)
  end
  
  def buyer_registered_in_last_thirty_days
    @start_of_days = (Date.today - 30.days).to_datetime
    @end_of_days = Date.today.beginning_of_day.to_datetime
    
    user_registered = User.joins(:company, :country).buyers.where.not(pass_code: nil).where(active_status: 'active', created: (@start_of_days..@end_of_days))
    
    return user_registered.size
  end
  
  def buyer_registered_in_last_thirty_days_data
    auto_comm = []
    @start_of_days = (Date.today - 30.days).to_datetime
    @end_of_days = Date.today.beginning_of_day.to_datetime
    
    user_registered = User.joins(:company, :country).buyers.where.not(pass_code: nil).where(active_status: 'active', created: (@start_of_days..@end_of_days)).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder')
    
    return format_output(user_registered)
  end  
  
  def buyer_not_seen_app_in_last_thirty_days
    @start_of_days = (Date.today - 30.days).to_datetime.strftime("%s")
    @end_of_days = Date.today.beginning_of_day.to_datetime.strftime("%s")
    
    user_ids = UserAnalytic.distinct(:user_id).where(access_time: (@start_of_days..@end_of_days)).select('user_id')        
    records = User.joins(:company, :country).activated_buyers.where.not(id: (user_ids.map {|u| u.user_id}))
    
    return records.size
  end
  
  def buyer_not_seen_app_in_last_thirty_days_data
    @start_of_days = (Date.today - 30.days).to_datetime.strftime("%s")
    @end_of_days = Date.today.beginning_of_day.to_datetime.strftime("%s")
    
    user_ids = UserAnalytic.distinct(:user_id).where(access_time: (@start_of_days..@end_of_days)).select('user_id')        
    records = User.joins(:company, :country).activated_buyers.where.not(id: (user_ids.map {|u| u.user_id})).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder,users.last_logged_in as last_viewed_date')
    
    return format_output(records)
  end  
  
  def vendor_registered_in_last_seven_days
    @start_of_days = (Date.today - 7.days).to_datetime
    @end_of_days = Date.today.beginning_of_day.to_datetime
    
    user_registered = User.joins(:company, :country).vendors.where.not(pass_code: nil).where(active_status: 'active', created: (@start_of_days..@end_of_days))
    
    return user_registered.size
  end
  
  def vendor_registered_in_last_seven_days_data
    auto_comm = []
    @start_of_days = (Date.today - 7.days).to_datetime
    @end_of_days = Date.today.beginning_of_day.to_datetime
    
    user_registered = User.joins(:company, :country).vendors.where.not(pass_code: nil).where(active_status: 'active', created: (@start_of_days..@end_of_days)).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder')
    
    return format_output(user_registered)
  end
  
  def vendor_registered_in_last_thirty_days
    @start_of_days = (Date.today - 30.days).to_datetime
    @end_of_days = Date.today.beginning_of_day.to_datetime
    
    user_registered = User.joins(:company, :country).vendors.where.not(pass_code: nil).where(active_status: 'active', created: (@start_of_days..@end_of_days))
    
    return user_registered.size
  end
  
  def vendor_registered_in_last_thirty_days_data
    auto_comm = []
    @start_of_days = (Date.today - 30.days).to_datetime
    @end_of_days = Date.today.beginning_of_day.to_datetime
    
    user_registered = User.joins(:company, :country).vendors.where.not(pass_code: nil).where(active_status: 'active', created: (@start_of_days..@end_of_days)).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder')
    
    return format_output(user_registered)
  end  
  
  def vendor_not_seen_app_in_last_thirty_days
    @start_of_days = (Date.today - 30.days).to_datetime.strftime("%s")
    @end_of_days = Date.today.beginning_of_day.to_datetime.strftime("%s")
    
    user_ids = UserAnalytic.distinct(:user_id).where(access_time: (@start_of_days..@end_of_days)).select('user_id')        
    records = User.joins(:company, :country).vendors.where.not(id: (user_ids.map {|u| u.user_id}))
    
    return records.size
  end
  
  def vendor_not_seen_app_in_last_thirty_days_data
    @start_of_days = (Date.today - 30.days).to_datetime.strftime("%s")
    @end_of_days = Date.today.beginning_of_day.to_datetime.strftime("%s")
    
    user_ids = UserAnalytic.distinct(:user_id).where(access_time: (@start_of_days..@end_of_days)).select('user_id')        
    records = User.joins(:company, :country).activated_vendors.where.not(id: (user_ids.map {|u| u.user_id})).select('users.id as id,users.name as user_name,users.phone as phone,companies.name as company_name,companies.city as city_name,countries.name as country_name,users.is_bidder,users.last_logged_in as last_viewed_date')
    
    return format_output(records)
  end 
  
  def buyer_price_and_port_report
    
  end
  
  def buyer_price_and_port_report_data
    sql = <<-SQL
    SELECT  c.name as company_name,city,co.name as country_name 
    ,marketing_incharge,
    GROUP_CONCAT(distinct(p.name)) as products,
     GROUP_CONCAT(distinct(po.name)) as portname  FROM companies c
    LEFT JOIN users_preferences vp 
    ON c.id=vp.company_id
    LEFT JOIN vendor_preferences_ports vpp
    ON vp.id= vpp.vendor_preference_id
    LEFT JOIN countries co
    ON co.id= c.country_id
    LEFT JOIN preferences p
    ON p.id= vp.preference_id
    LEFT JOIN ports po
    ON po.id= vpp.port_id
    where c.bussiness_type = 'import'
    and p.parent_id != 0
    group by c.id;
    SQL

    records_array = Company.find_by_sql(sql)  
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        company_name: r.company_name,
        city: r.city,
        country: r.country_name,
        marketing_incharge: r.marketing_incharge,
        products: r.products,
        portname: r.portname        
      }
    end 
    
    return records          
  end
  
  def buyer_price_report
    
  end
  
  def buyer_price_report_data
    sql = <<-SQL
    SELECT  c.name as company_name,city,co.name as country_name 
    ,marketing_incharge,
    GROUP_CONCAT(distinct(p.name)) as products  FROM companies c
    LEFT JOIN users_preferences vp 
    ON c.id=vp.company_id
    LEFT JOIN vendor_preferences_ports vpp
    ON vp.id= vpp.vendor_preference_id
    LEFT JOIN countries co
    ON co.id= c.country_id
    LEFT JOIN preferences p
    ON p.id= vp.preference_id
    LEFT JOIN ports po
    ON po.id= vpp.port_id
    where c.bussiness_type = 'import'
    and p.parent_id != 0
    group by c.id;
    SQL

    records_array = Company.find_by_sql(sql)  
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        company_name: r.company_name,
        city: r.city,
        country: r.country_name,
        marketing_incharge: r.marketing_incharge,
        products: r.products     
      }
    end 
    
    return records          
  end
  
  def vendor_price_and_port_report
    
  end
  
  def vendor_price_and_port_report_data
    sql = <<-SQL
    SELECT distinct  c.name as company_name,city,co.name as country_name 
    ,marketing_incharge,
    GROUP_CONCAT(distinct(p.name)) as products,
     GROUP_CONCAT(distinct(po.name)) as portname  FROM companies c
    LEFT JOIN vendor_preferences vp 
    ON c.id=vp.company_id
    LEFT JOIN vendor_preferences_ports vpp
    ON vp.id= vpp.vendor_preference_id
    LEFT JOIN countries co
    ON co.id= c.country_id
    LEFT JOIN preferences p
    ON p.id= vp.preference_id
    LEFT JOIN ports po
    ON po.id= vpp.port_id
    where c.bussiness_type = 'export'
    and p.parent_id != 0
    group by c.id;
    SQL

    records_array = Company.find_by_sql(sql)  
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        company_name: r.company_name,
        city: r.city,
        country: r.country_name,
        marketing_incharge: r.marketing_incharge,
        products: r.products,
        portname: r.portname        
      }
    end 
    
    return records          
  end
  
  def vendor_price_report
    
  end
  
  def vendor_price_report_data
    sql = <<-SQL
    SELECT distinct  c.name as company_name,city,co.name as country_name 
    ,marketing_incharge,
    GROUP_CONCAT(distinct(p.name)) as products FROM companies c
    LEFT JOIN vendor_preferences vp 
    ON c.id=vp.company_id
    LEFT JOIN vendor_preferences_ports vpp
    ON vp.id= vpp.vendor_preference_id
    LEFT JOIN countries co
    ON co.id= c.country_id
    LEFT JOIN preferences p
    ON p.id= vp.preference_id
    LEFT JOIN ports po
    ON po.id= vpp.port_id
    where c.bussiness_type = 'export'
    and p.parent_id != 0
    group by c.id;
    SQL

    records_array = Company.find_by_sql(sql)  
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        company_name: r.company_name,
        city: r.city,
        country: r.country_name,
        marketing_incharge: r.marketing_incharge,
        products: r.products     
      }
    end 
    
    return records          
  end

  def unregistered_neutral_buyer_companies
    buyer_companies = Company.joins(:country, :users).buyer_companies.where(companies: {raiting: 'unknown'}, users: {is_bidder: true}).select('companies.name as company_name, companies.city, countries.name as country_name, users.name')

    return buyer_companies.size    
  end

  def unregistered_neutral_buyer_companies_data    
    buyer_companies = Company.joins(:country, :users).buyer_companies.where(companies: {raiting: 'unknown'}, users: {is_bidder: true}).select('companies.name as company_name, companies.city, countries.name as country_name, users.name')
    
    return format_output(buyer_companies)    
  end  

  def unregistered_negative_buyer_companies
    buyer_companies = Company.joins(:country, :users).buyer_companies.where(companies: {raiting: 'negative'}, users: {is_bidder: true}).select('companies.name as company_name, companies.city, countries.name as country_name, users.name')

    return buyer_companies.size    
  end

  def unregistered_negative_buyer_companies_data    
    buyer_companies = Company.joins(:country, :users).buyer_companies.where(companies: {raiting: 'negative'}, users: {is_bidder: true}).select('companies.name as company_name, companies.city, countries.name as country_name, users.name')
    
    return format_output(buyer_companies)    
  end    
  
  # number_of_buyer_companies_got_registered_with_user_logged_in
  # number_of_buyer_companies_got_registered_with_user_logged_in_data
  # number_of_buyer_companies_got_registered_with_user_not_logged_in
  # number_of_buyer_companies_got_registered_with_user_not_logged_in_data
  
  def format_output(resp)
    r = []

    resp.each_with_index do |i, index|
      attrs = i.attributes.keys
      attrs.delete("id")
      _h = {}
      _h.merge!(serial_no: index+1)
      attrs.each do |a|
        _h.merge!("#{a}": i[a])
      end
      r << _h
    end 
    
    return r   
  end
  
  
  # This report is for buyer info sheet
  def get_report
    [      
      {
        key: "auto_communication_report_today_data",
        value: auto_communication_report_today,
        humanize: "Auto Communication Tracking Today"
      },
      {
        key: "auto_communication_report_yesterday_data",
        value: auto_communication_report_yesterday,
        humanize: "Auto Communication Tracking Yesterday"
      },
      {
        key: "number_of_buyer_companies_got_registered_data",
        value: number_of_buyer_companies_got_registered,
        humanize: "Buyer Companies Available In MMI - Both Registered and Unregistered"
      },
      {
        key: "number_of_buyer_companies_got_registered_with_user_logged_in_data",
        value: number_of_buyer_companies_got_registered_with_user_logged_in,
        humanize: "Buyer Companies Available In MMI - Registered : Positive"
      },
      {
        key: "number_of_buyer_companies_got_registered_with_user_not_logged_in_data",
        value: number_of_buyer_companies_got_registered_with_user_not_logged_in,
        humanize: "Buyer Companies Available In MMI - Unregistered : Positive"
      },
      {
        key: "unregistered_neutral_buyer_companies_data",
        value: unregistered_neutral_buyer_companies,
        humanize: "Buyer Companies Available in MMI - Unregistered : Neutral"
      },
      {
        key: "unregistered_negative_buyer_companies_data",
        value: unregistered_negative_buyer_companies,
        humanize: "Buyer Companies Available in MMI - Unregistered - Negative"
      },      
      {
        key: "number_of_buyer_companies_got_registered_no_user_available_data",
        value: number_of_buyer_companies_got_registered_no_user_available,
        humanize: "Buyer Companies Available In MMI - Without Any Users associated"
      },                  
      {
        key: "number_of_registered_logged_in_buyers_data",
        value: number_of_registered_logged_in_buyers,
        humanize: "Registered Logged in Buyers"
      },
      {
        key: "number_of_registered_logged_in_bidder_buyers_data",
        value: number_of_registered_logged_in_bidder_buyers,
        humanize: "Registered Logged in Bidders"
      },
      {
        key: "number_of_registered_logged_in_non_bidder_buyers_data",
        value: number_of_registered_logged_in_non_bidder_buyers,
        humanize: "Registered Logged in Team Members"
      },
      {
        key: "number_of_buyer_not_generated_otp_but_available_in_the_system_data",
        value: number_of_buyer_not_generated_otp_but_available_in_the_system,
        humanize: "Unregistered Buyers - Not Yet Downloaded the App"
      },
      {
        key: "number_of_buyer_generated_otp_but_not_set_passcode_data",
        value: number_of_buyer_generated_otp_but_not_set_passcode,
        humanize: "Buyers Generated OTP But Not Set Passcode"
      },
      {
        key: "number_of_buyer_generated_otp_set_passcode_not_logged_in_data",
        value: number_of_buyer_generated_otp_set_passcode_not_logged_in,
        humanize: "Buyers Generated OTP, Set Passcode But Not Logged in"
      },
      {
        key: "number_of_buyer_not_using_latest_app_version_data",
        value: number_of_buyer_not_using_latest_app_version,
        humanize: "Registered Buyers Who Are Not On The Latest Version Of The App"
      },
      {
        key: "buyer_not_seen_app_last_two_months_data",
        value: buyer_not_seen_app_last_two_months,
        humanize: "Registered Bidder Buyers Who Have Not Visited Sinse Last 2 Months"
      },
      {
        key: "number_of_buyer_companies_kyc_approved_data",
        value: number_of_buyer_companies_kyc_approved,
        humanize: "Registered Companies Who Have KYC Approved"
      },
      {
        key: "number_of_buyer_companies_bank_details_approved_data",
        value: number_of_buyer_companies_bank_details_approved,
        humanize: "Registered Companies Who Have Bank Details Approved"
      },
      {
        key: "number_of_buyer_companies_business_ready_data",
        value: number_of_buyer_companies_business_ready,
        humanize: "Registered Companies Who Are Business Ready, KYC and Bank Details Both Approved"
      },
      {
        key: "number_of_buyer_companies_who_have_bought_on_app_data",
        value: number_of_buyer_companies_who_have_bought_on_app,
        humanize: "Registered Companies Who Have Bought On App, Till Date"
      },
      {
        key: "till_time_today_no_of_buyer_visited_data",
        value: till_time_today_no_of_buyer_visited,
        humanize: "Till Time Today Number Of Bidders Who Visited The App"
      },
      {
        key: "till_time_today_no_of_buyer_brought_on_app_data",
        value: till_time_today_no_of_buyer_brought_on_app,
        humanize: "Till Time Today Number Of Buyers Who Bought On The App"
      },
      {
        key: "till_time_today_total_quantity_brought_on_app_data",
        value: till_time_today_total_quantity_brought_on_app,
        humanize: "Till Time Today Total Quantity Bought On The App"
      },
      {
        key: "till_time_today_no_of_buyer_posted_requirement_data",
        value: till_time_today_no_of_buyer_posted_requirement,
        humanize: "Till Time Today Number Of Buyers Who Posted Requirements"
      },
      {
        key: "till_time_today_total_no_requirement_data",
        value: till_time_today_total_no_requirement,
        humanize: "Till Time Today Total Number Of Requirements Posted On App"
      },      
      {
        key: "this_month_total_quantity_bought_on_app_data",
        value: this_month_total_quantity_bought_on_app,
        humanize: "This Month Total Quantity Bought On The App"
      },
      {
        key: "this_month_total_number_of_customer_who_bought_on_app_data",
        value: this_month_total_number_of_customer_who_bought_on_app,
        humanize: "This Month Total Number Of Buyers Who Bought On The App"
      },
      {
        key: "till_time_today_buyers_who_sent_inapp_mail_data",
        value: till_time_today_buyers_who_sent_inapp_mail,
        humanize: "Till Time Today Number Of Buyers Who Sent Inapp Mail"
      },
      {
        key: "buyer_registered_in_last_seven_days_data",
        value: buyer_registered_in_last_seven_days,
        humanize: "Buyer registered in last seven days"
      },
      {
        key: "buyer_registered_in_last_thirty_days_data",
        value: buyer_registered_in_last_thirty_days,
        humanize: "Buyer registered in last thirty days"
      },
      {
        key: "buyer_not_seen_app_in_last_thirty_days_data",
        value: buyer_not_seen_app_in_last_thirty_days,
        humanize: "Buyer - both bidder and team members, not seen app in last thirty days"
      },
      {
        key: "vendor_registered_in_last_seven_days_data",
        value: vendor_registered_in_last_seven_days,
        humanize: "Vendor registered in last seven days"
      },
      {
        key: "vendor_registered_in_last_thirty_days_data",
        value: vendor_registered_in_last_thirty_days,
        humanize: "Vendor registered in last thirty days"
      },
      {
        key: "vendor_not_seen_app_in_last_thirty_days_data",
        value: vendor_not_seen_app_in_last_thirty_days,
        humanize: "Vendor - both bidder and team members, not seen app in last thirty days"
      },
      {
        key: "buyer_price_and_port_report_data",
        value: buyer_price_and_port_report,
        humanize: "Buyer Product and Port Report"
      },
      {
        key: "buyer_price_report_data",
        value: buyer_price_report,
        humanize: "Buyer Product Report"
      },
      {
        key: "vendor_price_and_port_report_data",
        value: vendor_price_and_port_report,
        humanize: "Vendor Product and Port Report"
      },
      {
        key: "vendor_price_report_data",
        value: vendor_price_report,
        humanize: "Vendor Product Report"
      },
      {
        key: "number_of_buyers_not_on_whatsapp_data",
        value: number_of_buyers_not_on_whatsapp,
        humanize: "Buyers not on whatsapp"
      },
      {
        key: "number_of_vendors_not_on_whatsapp_data",
        value: number_of_vendors_not_on_whatsapp,
        humanize: "Vendors not on whatsapp"
      }
    ]    
  end    
    
  def generation_of_sales_contract_pending
    Vw::GenerationOfSalesContractPending.all.size        
  end
  
  def generation_of_sales_contract_pending_data
    records_array = Vw::GenerationOfSalesContractPending.all 
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        sales_date: r.sales_date,
        sales_contract_number: r.sales_contract_number,
        number_of_days_since_sales_was_confirmed: r.number_of_days_since_sales_was_confirmed,
        company_name: r.company_name,
        material: r.material,
        origin_name: r.origin_name,
        contract_quantity: r.contract_quantity,
        sale_price: r.sale_price,
        destination_port_name: r.destination_port_name,
        vendor_name: r.vendor_name,
        vendor_country: r.vendor_country
      }
    end 
    
    return records          
  end
  
  def upload_of_signed_sales_contract_pending
    Vw::UploadOfSignedSalesContractPending.all.size            
  end
  
  def upload_of_signed_sales_contract_pending_data
    records_array = Vw::UploadOfSignedSalesContractPending.all 
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        sales_date: r.sales_date,
        number_of_days_since_sales_contract_was_generated: r.number_of_days_since_sales_contract_was_generated,
        company_name: r.company_name,
        sales_contract_number: r.sales_contract_number,
        material: r.material,
        origin_name: r.origin_name,
        contract_quantity: r.contract_quantity,
        sale_price: r.sale_price.to_i,
        destination_port_name: r.destination_port_name,
      }
    end 
    
    return records        
  end
  
  def approval_of_signed_sales_contract_pending
    Vw::ApprovalOfSignedSalesContractPending.all.size       
  end
  
  def approval_of_signed_sales_contract_pending_data    
    records_array = Vw::ApprovalOfSignedSalesContractPending.all 
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        sales_date: r.sales_date,
        number_of_days_since_sales_was_uploaded: r.number_of_days_since_sales_was_uploaded,
        company_name: r.company_name,
        sales_contract_number: r.sales_contract_number,
        material: r.material,
        origin_name: r.origin_name,
        contract_quantity: r.contract_quantity,
        sale_price: r.sale_price.to_i,
        destination_port_name: r.destination_port_name        
      }
    end 
    
    return records  
  end
  
  def advance_payment_pending
    AdvancePaymentPending.all.size   
  end
  
  def advance_payment_pending_data
    records_array = AdvancePaymentPending.all
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        sales_date: r.sales_date,
        sales_price: r.sales_price,
        number_of_days_since_sales_was_confirmed: r.number_of_days_since_sales_was_confirmed,
        customer_name: r.customer_name,
        company_name: r.company_name,
        sales_contract_number: r.sales_contract_number,
        material: r.material,
        origin: r.origin,
        contract_quantity: r.contract_quantity,
        advance_to_pay: r.advance_to_pay,
        advance_received: r.advance_received,
        balance_advance_amount: r.balance_advance_amount
      }
    end 
    
    return records      
  end
  
  def advance_payment_acknowledgement_pending
    Vw::AdvancePaymentAcknowledgementPending.all.size
  end
  
  def advance_payment_acknowledgement_pending_data        
    records_array = Vw::AdvancePaymentAcknowledgementPending.all
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        sales_date: r.sales_date,
        number_of_days_since_paymentdate: r.number_of_days_since_paymentdate,
        company_name: r.company_name,
        sales_contract_number: r.sales_contract_number,
        material: r.material,
        origin_name: r.origin_name,
        contract_quantity: r.contract_quantity,
        sale_price: r.sale_price.to_i,
        advance_to_pay: r.advance_to_pay,
        advance_received: r.advance_received,
        balance: r.balance
      }
    end 
    
    return records
  end
  
  def shipment_booking_pending
    Vw::ShipmentBookingPending.all.size
  end
  
  def shipment_booking_pending_data      
    records_array = Vw::ShipmentBookingPending.all
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        sales_date: r.sales_date,
        number_of_days_since_otp_date: r.number_of_days_since_otp_date,
        company_name: r.company_name,
        contract_number: r.contract_number,
        material: r.material,
        origin_name: r.origin_name,
        contract_quantity: r.contract_quantity,
        container_series: r.container_series,
        sale_price: r.sale_price.to_i,
        destination_port_name: r.destination_port_name,
        vendor_name: r.vendor_name,
        vendor_country: r.vendor_country
      }
    end 
    
    return records
  end
  
  # CORRECT DATA OF SALE PRICE SALES DATE
  def loading_details_pending
    Vw::LoadingDetailsPending.all.size
  end

  def loading_details_pending_data    
    records_array = Vw::LoadingDetailsPending.all
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        sales_date: r.sales_date,
        number_of_days_since_cut_off_date: r.number_of_days_since_cut_off_date,
        company_name: r.company_name,
        contract_number: r.contract_number,
        material: r.material,
        cut_off_date: r.cut_off_date,
        contract_quantity: r.contract_quantity,
        container_series: r.container_series,
        container_number: r.container_number,
        sale_price: r.sale_price.to_i,
        destination_port_name: r.destination_port_name,
        vendor_name: r.vendor_name,
        vendor_country: r.vendor_country
      }
    end 
    
    return records
  end

  def draft_bl_reported
    Vw::DraftBlReported.all.size
  end
  
  def draft_bl_reported_data    
    records_array = Vw::DraftBlReported.all
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        sales_date: r.sales_date,
        number_of_days_since_draft_bl_uploaded: r.number_of_days_since_draft_bl_uploaded,
        company_name: r.company_name,
        contract_number: r.contract_number,
        material: r.material,
        draft_bl_uploaded_date: r.draft_bl_uploaded_date,
        container_series: r.container_series,
        loaded_net_quantity: r.loaded_net_quantity,
        container_number: r.container_number,
        bill_of_loading_number: r.bill_of_loading_number,
        sale_price: r.sale_price.to_i,
        destination_port_name: r.destination_port_name,
        vendor_name: r.vendor_name,
        vendor_country: r.vendor_country
      }
    end 
    
    return records   
  end  
  
  def draft_bl_approval_pending
    Vw::DraftBlApprovalPending.all.size
  end
  
  def draft_bl_approval_pending_data    
    records_array = Vw::DraftBlApprovalPending.all
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        sales_date: r.sales_date,
        number_of_days_since_draft_bl_uploaded: r.number_of_days_since_draft_bl_uploaded,
        company_name: r.company_name,
        contract_number: r.contract_number,
        material: r.material,
        draft_bl_uploaded_date: r.draft_bl_uploaded_date,
        container_series: r.container_series,
        loaded_net_quantity: r.loaded_net_quantity,
        container_number: r.container_number,
        bill_of_loading_number: r.bill_of_loading_number,
        sale_price: r.sale_price.to_i,
        destination_port_name: r.destination_port_name,
        vendor_name: r.vendor_name,
        vendor_country: r.vendor_country
      }
    end 
    
    return records   
  end

  def draft_bl_loading_pending
    Vw::DraftBlLoadingPending.all.size
  end
  
  def draft_bl_loading_pending_data    
    records_array = Vw::DraftBlLoadingPending.all
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        sales_date: r.sales_date,
        number_of_days_since_draft_bl_uploaded: r.number_of_days_since_draft_bl_uploaded,
        company_name: r.company_name,
        contract_number: r.contract_number,
        material: r.material,
        draft_bl_uploaded_date: r.draft_bl_uploaded_date,
        container_series: r.container_series,
        loaded_net_quantity: r.loaded_net_quantity,
        container_number: r.container_number,
        bill_of_loading_number: r.bill_of_loading_number,
        sale_price: r.sale_price.to_i,
        destination_port_name: r.destination_port_name,
        vendor_name: r.vendor_name,
        vendor_country: r.vendor_country
      }
    end 
    
    return records   
  end  
  
  # Need to call api to check final payment/invoice payment if more than 100 is the balance then show
  # api_v4/payment/invoice_payment/(:num)
  # by passing the invoice number
  def eta_report
    EtaReport.all.size  
  end
  
  def eta_report_data
    records_array = EtaReport.all 
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        sales_date: r.sales_date,
        eta_date: r.eta_date,
        last_updated: r.last_updated,
        company_name: r.company_name,
        contract_number: r.contract_number,
        material: r.material,
        origin_name: r.origin_name,
        container_series: r.container_series,
        loaded_net_quantity: r.loaded_net_quantity,
        container_number: r.container_number,
        sale_price: r.sale_price,
        destination_port_name: r.destination_port_name,
        vendor_name: r.vendor_name,
        vendor_country: r.vendor_country,
        link_to_update_eta: r.link_to_update_eta
        
      }
    end 
    
    return records        
  end
  
  def courier_details_pending
    CourierDetailsPendingDetailsReport.all.size
  end
  
  def courier_details_pending_data
    records_array = CourierDetailsPendingDetailsReport.all     
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        sales_date: r.sales_date,
        number_of_days_since_original_bl_uploaded: r.number_of_days_since_original_bl_uploaded,
        company_name: r.company_name,
        contract_number: r.contract_number,
        invoice_number: r.invoice_number,
        material: r.material,
        origin_name: r.origin_name,
        container_series: r.container_series,
        loaded_net_quantity: r.loaded_net_quantity,
        container_number: r.container_number,
        eta: r.eta,
        sale_price: r.sale_price.to_i,
        destination_port_name: r.destination_port_name,
        vendor_name: r.vendor_name,
        vendor_country: r.vendor_country
      }
    end 
    
    return records    
  end
  
  def final_invoice_payment_pending
    FinalInvoicePaymentPendingDetailReport.all.size
  end
  
  def final_invoice_payment_pending_data
    records_array = FinalInvoicePaymentPendingDetailReport.all     
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        sales_date: r.sales_date,
        number_of_days_since_eta_has_passed: r.number_of_days_since_eta_has_passed,
        company_name: r.company_name,
        contract_number: r.contract_number,
        material: r.material,
        sale_price: r.sale_price,
        loaded_net_quantity: r.loaded_net_quantity,
        container_series: r.container_series,
        container_number: r.container_number,
        invoice_number: r.invoice_number,
        final_invoice_amount: r.final_invoice_amount,
        advance_amount_recevied: r.advance_amount_recevied,
        final_invoice_amount_received: r.final_invoice_amount_received,
        balance_final_invoice_amount: r.balance_final_invoice_amount
      }
    end 
    
    return records        
  end
  
  def final_invoice_payment_approval_pending
    FinalInvoicePaymentApprovalPendingDetailReport.all.size
  end
  
  def final_invoice_payment_approval_pending_data
    records_array = FinalInvoicePaymentApprovalPendingDetailReport.all     
    
    records = []
    records_array.each_with_index do |r, i|
      records << {
        serial_no: i+1,
        sales_date: r.sales_date,
        number_of_days_since_eta_has_passed: r.number_of_days_since_eta_has_passed,
        company_name: r.company_name,
        contract_number: r.contract_number,
        material: r.material,
        sale_price: r.sale_price,
        loaded_net_quantity: r.loaded_net_quantity,
        container_series: r.container_series,
        container_number: r.container_number,
        invoice_number: r.invoice_number,
        final_invoice_amount: r.final_invoice_amount,
        advance_amount_recevied: r.advance_amount_recevied,
        final_invoice_amount_received: r.final_invoice_amount_received,
        balance_final_invoice_amount: r.balance_final_invoice_amount
      }
    end 
    
    return records    
  end
  
  def exposure_limit_partywise
    
  end
  
  def exposure_limit_partywise_data
    
  end
  
  def sales_report_partywise
    
  end
  
  def sales_report_partywise_data
    
  end
  
  # This is Buyer Dash Board Reports
  def buyer_dash_board_reports
    [
      {
        key: "generation_of_sales_contract_pending_data",
        value: generation_of_sales_contract_pending,
        humanize: "Generation of Sales Contract Pending"
      },
      {
        key: "upload_of_signed_sales_contract_pending_data",
        value: upload_of_signed_sales_contract_pending,
        humanize: "Upload of Signed Sales Contract Pending"
      },
      {
        key: "approval_of_signed_sales_contract_pending_data",
        value: approval_of_signed_sales_contract_pending,
        humanize: "Approval of Signed Sales Contract Pending"
      },
      {
        key: "advance_payment_pending_data",
        value: advance_payment_pending,
        humanize: "Advance Payment Pending"
      },
      {
        key: "advance_payment_acknowledgement_pending_data",
        value: advance_payment_acknowledgement_pending,
        humanize: "Advance Payment Acknowledgement Pending"
      },
      {
        key: "shipment_booking_pending_data",
        value: shipment_booking_pending,
        humanize: "Shipment Booking Pending (10 Days after the sales contract otp is generated)"
      },
      {
        key: "loading_details_pending_data",
        value: loading_details_pending,
        humanize: "Loading Details Pending"
      },
      {
        key: "draft_bl_reported_data",
        value: draft_bl_reported,
        humanize: "Draft BL Reported Data"
      },
      {
        key: "draft_bl_approval_pending_data",
        value: draft_bl_approval_pending,
        humanize: "Draft BL Approval Pending"
      },
      {
        key: "draft_bl_loading_pending_data",
        value: draft_bl_loading_pending,
        humanize: "Draft BL Loading Pending"
      },
      {
        key: "eta_report_data",
        value: eta_report,
        humanize: "ETA Report"
      },
      {
        key: "courier_details_pending_data",
        value: courier_details_pending,
        humanize: "Courier Details Pending"
      },
      {
        key: "final_invoice_payment_pending_data",
        value: final_invoice_payment_pending,
        humanize: "Final Invoice Payment Pending"
      },
      {
        key: "final_invoice_payment_approval_pending_data",
        value: final_invoice_payment_approval_pending,
        humanize: "Final Invoice Payment Approval Pending"
      },
      {
        key: "exposure_limit_partywise_data",
        value: exposure_limit_partywise,
        humanize: "Exposure Limit Partywise"
      },
      {
        key: "sales_report_partywise_data",
        value: sales_report_partywise,
        humanize: "Sales Report Partywise"
      }
    ]
  end
end

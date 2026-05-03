class OfficeEverydayReportPrepare
  def initialize
    @buyer_ids = User.activated_buyers.map {|b| b.id}
    @vendor_ids = User.activated_vendors.map {|b| b.id}
    @buyer_bidder_ids = User.activated_bidder_buyers.map {|b| b.id}
    @vendor_bidder_ids = User.activated_bidder_vendors.map {|b| b.id}    
    @start_of_yesterday_long_format = Date.yesterday.beginning_of_day
    @end_of_yesterday_long_format = Date.yesterday.end_of_day
    @start_of_yesterday = Date.yesterday.beginning_of_day.strftime("%s")
    @end_of_yesterday = Date.yesterday.end_of_day.strftime("%s")
    @start_of_two_months_back = (Date.today-2.month).strftime("%s")
    @end_of_yesterday = Date.yesterday.end_of_day.strftime("%s")
    @vendor_company_ids = Company.vendor_companies.map {|b| b.id}
  end
  
  def prepare_data
    office_everyday_report = OfficeEverydayReport.new()
    office_everyday_report.report_date = Date.yesterday.to_datetime
    office_everyday_report.no_of_buyer_visited = no_of_buyer_visited_data
    office_everyday_report.total_no_requirement = total_no_requirement_data
    office_everyday_report.no_of_buyer_posted_requirement = no_of_buyer_posted_requirement_data
    office_everyday_report.no_of_buyer_brought_on_app = no_of_buyer_brought_on_app_data
    office_everyday_report.no_of_container_brought_on_app = no_of_container_brought_on_app_data
    office_everyday_report.total_quantity_brought_on_app = total_quantity_brought_on_app_data
    office_everyday_report.no_of_buyer_got_registered = no_of_buyer_got_registered_data
    office_everyday_report.no_of_buyer_available_in_the_app = no_of_buyer_available_in_the_app_data
    office_everyday_report.data_of_buyer_not_seen_app_last_two_months = data_of_buyer_not_seen_app_last_two_months_data
    office_everyday_report.no_of_vendor_visited = no_of_vendor_visited_data
    office_everyday_report.total_no_offers = total_no_offer_data
    office_everyday_report.no_of_vendor_posted_offer = no_of_vendor_posted_offer_data
    office_everyday_report.no_of_vendor_sold_on_app = no_of_vendor_sold_on_app_data
    office_everyday_report.no_of_container_sold_on_app = no_of_container_sold_on_app_data
    office_everyday_report.total_quantity_sold_on_app = total_quantity_sold_on_app_data
    office_everyday_report.no_of_vendor_got_registered = no_of_vendor_got_registered_data
    office_everyday_report.no_of_vendor_available_in_the_app = no_of_vendor_available_in_the_app_data
    office_everyday_report.data_of_vendor_not_seen_app_last_two_months = data_of_vendor_not_seen_app_last_two_months_data
    office_everyday_report.save
  end

  def no_of_buyer_visited_data
    puts "Executing and populating no_of_buyer_visited_data"
    
    no_of_buyer_visited = UserAnalytic.where(access_time: (@start_of_yesterday..@end_of_yesterday), user_id: @buyer_bidder_ids).group(:user_id)
    
    return no_of_buyer_visited.size.keys.size
  end

  def total_no_requirement_data
    puts "Executing and populating total_no_requirement_data"
    
    buyer_posted_requirements = Requirement.where("created > ? AND created < ?", @start_of_yesterday_long_format, @end_of_yesterday_long_format)
    
    return buyer_posted_requirements.size
  end
  
  def no_of_buyer_posted_requirement_data
    puts "Executing and populating no_of_buyer_posted_requirement_data"
    
    buyer_posted_requirements = Requirement.where("created > ? AND created < ?", @start_of_yesterday_long_format, @end_of_yesterday_long_format).group(:user_id)
    
    return buyer_posted_requirements.size.keys.size
  end

  def no_of_buyer_brought_on_app_data
    puts "Executing and populating no_of_buyer_brought_on_app_data"
    
   buyer_brought = UsersBid.where("created > ? AND created < ?", @start_of_yesterday_long_format, @end_of_yesterday_long_format).where(status: 'won')
    
    return buyer_brought.size    
  end

  def no_of_container_brought_on_app_data
  end

  def total_quantity_brought_on_app_data
    puts "Executing and populating total_quantity_brought_on_app_data"
    
    buyer_brought = UsersBid.where("created > ? AND created < ?", @start_of_yesterday_long_format, @end_of_yesterday_long_format).where(status: 'won')
    total_in_mt = buyer_brought.map {|b| b.bid_quantity}
    
    return total_in_mt.sum    
  end

  def no_of_buyer_got_registered_data
    puts "Executing and populating no_of_buyer_got_registered_data"
    
    buyer_visited_yesterday = UserAnalytic.distinct(:user_id).where(access_time: (@start_of_yesterday..@end_of_yesterday), user_id: @buyer_ids)
    buyer_visited_yesterday_id = (buyer_visited_yesterday.map {|b| b.user_id}).uniq
    first_time_logged_in = []
    buyer_visited_yesterday_id.each do |u_id|
      user = User.find(u_id)
      unless user.user_analytics.where.not(access_time: (@start_of_yesterday..@end_of_yesterday)).length > 0
        first_time_logged_in << user
      end
    end
    
    # Old implementation =========================
    # buyer_registered_yesterday = User.joins(:company).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive'}).where("users.created > ? AND users.created < ?", @start_of_yesterday_long_format, @end_of_yesterday_long_format)
    
    return first_time_logged_in.size      
  end

  def no_of_buyer_available_in_the_app_data
    puts "Executing and populating no_of_buyer_available_in_the_app_data"
    
    return @buyer_bidder_ids.size
  end

  def data_of_buyer_not_seen_app_last_two_months_data
    puts "Executing and populating data_of_buyer_not_seen_app_last_two_months_data"
    
    buyer_visited = UserAnalytic.distinct(:user_id).where(access_time: (@start_of_two_months_back..@end_of_yesterday), user_id: @buyer_ids)
    buyer_visited_id = (buyer_visited.map {|b| b.user_id}).uniq
    buyers_not_visited_ids = (@buyer_ids - buyer_visited_id)
    buyers = User.where(id: buyers_not_visited_ids, is_bidder: true)
    
    return buyers.map {|b| "#{b.name} | #{b.company.try(:name)} | (#{b.phone})"}
  end

  def no_of_vendor_visited_data
    puts "Executing and populating no_of_vendor_visited_data"
    
    no_of_vendor_visited = UserAnalytic.where(access_time: (@start_of_yesterday..@end_of_yesterday), user_id: @vendor_bidder_ids).group(:user_id)
    
    return no_of_vendor_visited.size.keys.size    
  end
  
  def total_no_offer_data
    puts "Executing and populating no_of_vendor_posted_offer_data"
    
    vendor_posted_offers = Bid.where("created > ? AND created < ?", @start_of_yesterday_long_format, @end_of_yesterday_long_format).where(company_id: @vendor_company_ids)
    
    return vendor_posted_offers.size        
  end

  def no_of_vendor_posted_offer_data
    puts "Executing and populating no_of_vendor_posted_offer_data"
    
    vendor_posted_offers = Bid.where("created > ? AND created < ?", @start_of_yesterday_long_format, @end_of_yesterday_long_format).where(company_id: @vendor_company_ids).group(:company_id)
    
    return vendor_posted_offers.size.keys.size 
  end

  def no_of_vendor_sold_on_app_data
    puts "Executing and populating no_of_vendor_sold_on_app_data"
    
    vendor_posted_offers_got_sold = Bid.distinct(:company_id).where("created > ? AND created < ?", @start_of_yesterday_long_format, @end_of_yesterday_long_format).where(company_id: @vendor_company_ids, is_sold: 1)
    
    return vendor_posted_offers_got_sold.size         
  end

  def no_of_container_sold_on_app_data
  end

  def total_quantity_sold_on_app_data
    puts "Executing and populating total_quantity_sold_on_app_data"
    
    vendor_posted_offers_got_sold = Bid.distinct(:company_id).where("created > ? AND created < ?", @start_of_yesterday_long_format, @end_of_yesterday_long_format).where(company_id: @vendor_company_ids, is_sold: 1)
    total_in_mt = vendor_posted_offers_got_sold.map {|b| b.users_bids}
    mt_total_qty = total_in_mt.flatten.map {|m| m.bid_quantity}    
    
    return total_in_mt.sum      
  end

  def no_of_vendor_got_registered_data
    puts "Executing and populating no_of_vendor_got_registered_data"
    
    vendor_registered_yesterday = User.joins(:company).where(companies: {bussiness_type: 'export'}, users: {rating: 'positive'}).where("users.created > ? AND users.created < ?", @start_of_yesterday_long_format, @end_of_yesterday_long_format)
    
    return vendor_registered_yesterday.size      
  end

  def no_of_vendor_available_in_the_app_data
    puts "Executing and populating no_of_vendor_available_in_the_app_data"
    
    return @vendor_bidder_ids.size
  end

  def data_of_vendor_not_seen_app_last_two_months_data
    puts "Executing and populating data_of_buyer_not_seen_app_last_two_months_data"
    
    vendor_visited = UserAnalytic.distinct(:user_id).where(access_time: (@start_of_two_months_back..@end_of_yesterday), user_id: @vendor_ids)
    vendor_visited_id = (vendor_visited.map {|b| b.user_id}).uniq
    vendors_not_visited_ids = (@vendor_ids - vendor_visited_id)
    vendors = User.where(id: vendors_not_visited_ids, is_bidder: true)
    
    return vendors.map {|b| "#{b.name} | #{b.company.try(:name)} | (#{b.phone})"}    
  end
    
  def send_out_sms_report
    prepare_data
    
    office_everyday_report = OfficeEverydayReport.last
    msg_sms = "No of buyer visited: #{office_everyday_report.no_of_buyer_visited}"
    msg_sms = msg_sms + "\nTotal requirements posted: #{office_everyday_report.total_no_requirement}"
    msg_sms = msg_sms + "\nNo of buyer posted requirement: #{office_everyday_report.no_of_buyer_posted_requirement}"
    msg_sms = msg_sms + "\nNo of buyer brought on app: #{office_everyday_report.no_of_buyer_brought_on_app}"
    # msg_sms = msg_sms + "\nNo of container brought on app yesterday: #{office_everyday_report.no_of_container_brought_on_app}"
    msg_sms = msg_sms + "\nTotal quantity brought on app: #{office_everyday_report.total_quantity_brought_on_app}"
    msg_sms = msg_sms + "\nNo of buyer got registered: #{office_everyday_report.no_of_buyer_got_registered}"
    msg_sms = msg_sms + "\nTotal no of buyer available in the app: #{office_everyday_report.no_of_buyer_available_in_the_app}"    
    msg_sms = msg_sms + "\nBuyers not seen app in last two months: #{office_everyday_report.data_of_buyer_not_seen_app_last_two_months.size}"    
    msg_sms = msg_sms + "\nNo of vendor visited: #{office_everyday_report.no_of_vendor_visited}"
    msg_sms = msg_sms + "\nTotal offers posted: #{office_everyday_report.total_no_offers}"
    msg_sms = msg_sms + "\nNo of vendor posted offer: #{office_everyday_report.no_of_vendor_posted_offer}"
    msg_sms = msg_sms + "\nNo of vendor sold on app: #{office_everyday_report.no_of_vendor_sold_on_app}"
    # msg_sms = msg_sms + "\nNo of container sold on app yesterday: #{office_everyday_report.no_of_container_sold_on_app}"
    msg_sms = msg_sms + "\nNo of quantity sold on app: #{office_everyday_report.total_quantity_sold_on_app}"
    msg_sms = msg_sms + "\nNo of vendor got registered: #{office_everyday_report.no_of_vendor_got_registered}"
    msg_sms = msg_sms + "\nTotal no of vendor available in the app: #{office_everyday_report.no_of_vendor_available_in_the_app}"
    msg_sms = msg_sms + "\nVendors not seen app in last two months: #{office_everyday_report.data_of_vendor_not_seen_app_last_two_months.size}"
    
    mail_address_email = "pratik.mehta@mscimpex.com,haveji1@mewamundy.com,chowdhury284@gmail.com"
    
    buyer_not_seen_app_last_two_months = ""
    office_everyday_report.data_of_buyer_not_seen_app_last_two_months.each_with_index do |oe, i|
      buyer_not_seen_app_last_two_months = buyer_not_seen_app_last_two_months + "<br> #{i} #{oe}"
    end
    
    UserMailer.with(mail_address_email: mail_address_email, subject: "Buyers not seen app in last two months", content_body: buyer_not_seen_app_last_two_months).basic_email.deliver_now 
    
    vendor_not_seen_app_last_two_months = ""
    office_everyday_report.data_of_vendor_not_seen_app_last_two_months.each_with_index do |oe, i|
      vendor_not_seen_app_last_two_months = vendor_not_seen_app_last_two_months + "<br> #{i+1}. #{oe}"
    end
        
    UserMailer.with(mail_address_email: mail_address_email, subject: "Vendors not seen app in last two months", content_body: vendor_not_seen_app_last_two_months).basic_email.deliver_now 
    
    
    # phones = (Rails.env == "development") ? ["919836157098"] : ["919836157098", "919886625719", "919886625721", "919900927000", "919513339915", "918867760010", "919513337058"]
    # phones.each do |phone_sms|
    #   from_sms = 'METLMN'           
    #   # system("curl -X POST  https://rest.nexmo.com/sms/json -d api_key=5421e7b2 -d api_secret=sOy0RCTJzeYElRWy -d to='#{phone_sms}' -d from='#{from_sms}' -d text='#{msg_sms}'")
    #   system("curl --request POST --url https://api.msg91.com/api/v2/sendsms --header 'authkey: 313870AYzsZeRx2plc5e23f2b3P1' --header 'content-type: application/json' --data '{ \"sender\": \"#{from_sms}\", \"route\": \"4\", \"sms\": [ { \"message\": \"#{CGI.escape(msg_sms)}\", \"to\": [ \"#{phone_sms}\" ] } ] }'")
    # end
  end
end

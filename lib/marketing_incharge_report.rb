class MarketingInchargeReport
  def self.populate
    sql = <<-SQL
    select users.id,users.* from users 
    join users_roles on users_roles.user_id = users.id 
    join roles on roles.id = users_roles.role_id 
    where roles.name = "marketing_incharge";
    SQL

    users = User.find_by_sql(sql)
    
    users.each do |user|
      buyer_companies = Company.where(marketing_incharge_email: user.email, bussiness_type: 'import')
      vendor_companies = Company.where(marketing_incharge_email: user.email, bussiness_type: 'export')
      
      buyer_company_ids = buyer_companies.map {|c| c.id}
      vendor_company_ids = vendor_companies.map {|c| c.id}
      
      @buyer_ids = User.joins(:company).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive', company_id: buyer_company_ids}).map {|u| u.id}
      @vendor_ids = User.joins(:company).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive', company_id: vendor_company_ids}).map {|u| u.id}
      @buyer_bidder_ids = User.joins(:company).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive', company_id: buyer_company_ids, is_bidder: true}).map {|u| u.id}
      @vendor_bidder_ids = User.joins(:company).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive', company_id: vendor_company_ids, is_bidder: true}).map {|u| u.id}        
      @start_of_yesterday_long_format = Date.yesterday.beginning_of_day
      @end_of_yesterday_long_format = Date.yesterday.end_of_day
      @end_of_today = Date.today.end_of_day
      @start_of_two_months_back = Date.today-2.month
      @start_of_one_months_back = Date.today-1.month
      @vendor_company_ids = vendor_company_ids  
      @buyer_company_ids = buyer_company_ids   
      
      # 1) Buyers who are positive and whose company is positive but has not yet generated OTP
      resp1 = []
      res = User.joins(:company, :country).select('companies.name as company_name, users.city as city, users.name as user_name, users.phone as mobile, users.is_bidder').where(users: {id: @buyer_ids}).buyer_not_generated_otp_but_available_in_the_system.map {|a| a.attributes}      
      res.each do |r|
        member_stat = (r["is_bidder"] == 1) ? "" : "(T)"
        resp1 << {
          'city' => r["city"],
          'company_name' => r["company_name"],
          'user_name' => "#{r['user_name']} #{member_stat}",
          'mobile' => r["mobile"]
        }
      end
      Rails.logger.info resp1
      
      # 2) Buyers Generated OTP but not set Passcode
      resp2 = []
      res = User.joins(:company, :country).select('companies.name as company_name, users.city, users.name as user_name, users.phone as mobile, users.is_bidder').where(users: {id: @buyer_ids}).buyer_generated_otp_but_not_set_passcode.map {|a| a.attributes}
      res.each do |r|
        member_stat = (r["is_bidder"] == 1) ? "" : "(T)"
        resp2 << {
          'city' => r["city"],
          'company_name' => r["company_name"],
          'user_name' => "#{r['user_name']} #{member_stat}",
          'mobile' => r["mobile"]
        }
      end
      Rails.logger.info resp2
      
      # 3) Buyers Generated OTP, Set Passcode but not Logged In
      resp3 = []      
      res = User.joins(:company, :country).select('distinct companies.name as company_name, users.city, users.id as user_id, users.name as user_name, users.phone as mobile, users.is_bidder').where(users: {id: @buyer_ids}).buyer_generated_otp_set_passcode_not_logged_in.map {|a| a.attributes}
      
      res.each do |r|
        member_stat = (r["is_bidder"] == 1) ? "" : "(T)"
        resp3 << {
          'city' => r["city"],
          'company_name' => r["company_name"],
          'user_name' => "#{r['user_name']} #{member_stat}",
          'mobile' => r["mobile"]
        }
      end
      Rails.logger.info resp3
    
      # 4) Buyers Have Not Seen app in Last two months - all bidders and team members
      # eliminate non logged in users not generated otp
      buyer_visited = User.where(id: @buyer_ids, last_logged_in: (@start_of_two_months_back..@end_of_today))
      buyer_visited_id = (buyer_visited.map {|b| b.id}).uniq
      logged_in_buyer_ids = User.joins(:company).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive', company_id: buyer_company_ids}).where.not(users: {last_logged_in: nil}).map {|u| u.id}      
      buyers_not_visited_ids = (logged_in_buyer_ids - buyer_visited_id)
      resp4 = []
      res = User.joins(:company, :country).select('companies.name as company_name, users.city, users.name as user_name, users.phone as mobile, users.is_bidder').where(id: buyers_not_visited_ids).map {|a| a.attributes}
      res.each do |r|
        member_stat = (r["is_bidder"] == 1) ? "" : "(T)"
        resp4 << {
          'city' => r["city"],
          'company_name' => r["company_name"],
          'user_name' => "#{r['user_name']} #{member_stat}",
          'mobile' => r["mobile"]
        }
      end
      Rails.logger.info resp4
          
      # 5) Buyers who have bought earlier on app but has not bought in last 2 month - list of bidders of those companies
      logged_in_buyer_ids = User.joins(:company).where(companies: {bussiness_type: 'import'}, users: {rating: 'positive', company_id: buyer_company_ids}).where.not(users: {last_logged_in: nil}).map {|u| u.id}            
      buyer_brought_two_months_back = UsersBid.where("created < ?", @start_of_one_months_back).where(status: 'won', user_id: logged_in_buyer_ids).map {|u| u.user_id}
      buyer_brought_within_two_months = UsersBid.where("created > ?", @start_of_one_months_back).where(status: 'won', user_id: logged_in_buyer_ids).map {|u| u.user_id}
      filtered_buyers = (buyer_brought_two_months_back - buyer_brought_within_two_months)
      resp5 = []
      res = User.joins(:company, :country).select('companies.name as company_name, users.city, users.name as user_name, users.phone as mobile, users.is_bidder').where(id: filtered_buyers, is_bidder: true).map {|a| a.attributes}
      res.each do |r|
        member_stat = (r["is_bidder"] == 1) ? "" : "(T)"
        resp5 << {
          'city' => r["city"],
          'company_name' => r["company_name"],
          'user_name' => "#{r['user_name']} #{member_stat}",
          'mobile' => r["mobile"]
        }
      end
      Rails.logger.info resp5
      
      # 6) List of Buyers visited last time report
      resp6 = []
      res = User.joins(:company, :country).select('companies.name as company_name, users.city, users.name as user_name, users.phone as mobile, users.last_logged_in as last_visited, users.is_bidder').where(users: {id: @buyer_ids}).map {|a| a.attributes}
      res.each do |r|
        member_stat = (r["is_bidder"] == 1) ? "" : "(T)"
        resp6 << {
          'city' => r["city"],
          'company_name' => r["company_name"],
          'user_name' => "#{r['user_name']} #{member_stat}",
          'mobile' => r["mobile"],
          'last_visited' => r["last_visited"]
        }
      end
      Rails.logger.info resp6
      
      # 7) List of Buyers business ready report
      resp7 = []
      res = User.joins(:company, :country).select('companies.id as company_id, companies.name as company_name, users.city, users.name as user_name, users.phone as mobile, users.is_bidder').where(users: {id: @buyer_ids}).map {|a| a.attributes}
      res.each do |r|
        business_ready = BusinessReadyBuyerCompanyReport.find_by(company_id: r["company_id"], kyc_approved: true, bank_approved: true) ? true : false        
        member_stat = (r["is_bidder"] == 1) ? "" : "(T)"
        resp7 << {
          'city' => r["city"],
          'company_name' => r["company_name"],
          'user_name' => "#{r['user_name']} #{member_stat}",
          'mobile' => r["mobile"],
          'business_ready' => business_ready
        }
      end
      Rails.logger.info resp7
      
      # 8) List of Buyers who are not on the latest version of the app
      resp8 = []
      app_build_version = AppBuildVersion.first
      buyer_app_versions = [app_build_version.buyer_android_version, app_build_version.buyer_iOs_version]
            
      res = User.joins(:company, :country).select('users.id as user_id, companies.id as company_id, companies.name as company_name, users.city, users.name as user_name, users.phone as mobile, users.is_bidder').where(users: {id: @buyer_ids}).map {|a| a.attributes}
      res.each do |r|
        member_stat = (r["is_bidder"] == 1) ? "" : "(T)"
        u = User.find(r["user_id"])
        if !buyer_app_versions.include?(u.device.try(:app_version_installed))
          resp8 << {
            'city' => r["city"],
            'company_name' => r["company_name"],
            'user_name' => "#{r['user_name']} #{member_stat}",
            'mobile' => r["mobile"]
          }          
        end        
      end
      Rails.logger.info resp8      
    
      if (resp1.size+resp2.size+resp3.size+resp4.size+resp5.size+resp6.size+resp7.size+resp8.size) > 0
        # EmailHelper.construct_conditional_email("MarketingInchargeReportEmail", "Email", "marketing_incharge", user, 'marketing_incharge', 100000000, {"resp1" => resp1, "resp2" => resp2, "resp3" => resp3, "resp4" => resp4, "resp5" => resp5 })
        communication_content = AutoCommunicationContent.find_by(
          communication_identifier: "MarketingInchargeReportEmail", 
          communication_type: "Email", 
          user_type: "marketing_incharge"
        )
        
        dynamic_vars = {"resp1" => resp1, "resp2" => resp2, "resp3" => resp3, "resp4" => resp4, "resp5" => resp5, "resp6" => resp6, "resp7" => resp7, "resp8" => resp8 }
        msg_email = Liquid::Template.parse(communication_content.content).render(dynamic_vars)
        email_subject = Liquid::Template.parse(communication_content.subject).render(dynamic_vars)
        
        UserMailer.with(mail_address_email: user.email, subject: email_subject, content_body: msg_email).basic_email.deliver_now 
      end      
    end
  end
end
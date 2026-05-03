class BuyerData
  # company
  # city
  # country
  # rating
  # total_number_registered_users
  # bidder_name
  # bidder_status
  # bidder_mobile
  # bidder_email
  # bidder_rating
  # bidder_passcode
  # bidder_first_registered_on
  # bidder_last_viewed_on
  # team_members
  # team_members_text
  def self.prepare
    BuyerCompanyDatum.delete_all
    
    companies = Company.where(bussiness_type: 'import')
    
    companies.each do |company|
      vd = BuyerCompanyDatum.new
      
      users = User.where(company_id: company.id)
      bidder = User.find_by(company_id: company.id, is_bidder: 1)
      users_without_bidder = User.where(company_id: company.id, is_bidder: [0,nil])

      begin
        # bidder_first_registered_on = bidder.device.try(:created) ? bidder.device.try(:created).strftime("%d-%m-%Y") : 'NOT FOUND'
        
        if bidder.device.try(:created)
          bidder_first_registered_on = bidder.device.try(:created).strftime("%d-%m-%Y")
        elsif UserAnalytic.where(user_id: bidder.id).size > 0
          bidder_first_registered_on = DateTime.strptime(UserAnalytic.where(user_id: bidder.id).order(id: 'asc').first.access_time,'%s').strftime("%d-%m-%Y") 
        else
          bidder_first_registered_on = 'NOT FOUND'
        end
        
        bidder_last_viewed_on = DateTime.strptime(UserAnalytic.where(user_id: bidder.id).order(id: 'desc').first.access_time,'%s').strftime("%d-%m-%Y")        
      rescue Exception => e
        bidder_first_registered_on = 'NOT FOUND'
        bidder_last_viewed_on = 'NOT FOUND'       
      end
      
        
      vd.company = company.name
      vd.city = company.city
      vd.country = Country.find(company.country_id).try(:name)
      vd.rating = company.raiting
      vd.total_number_registered_users = users.size
      vd.bidder_name = bidder.try(:name)
      vd.bidder_status = bidder.try(:active_status)
      vd.bidder_mobile = bidder.try(:phone)
      vd.bidder_email = bidder.try(:email)
      vd.bidder_rating = bidder.try(:rating)
      vd.bidder_passcode = bidder.try(:pass_code)
      vd.bidder_first_registered_on = bidder_first_registered_on
      vd.bidder_last_viewed_on = bidder_last_viewed_on
      
      j = []
      t = ""
      users_without_bidder.each do |u|
        begin
          u_first_registered_on = u.device.try(:created) ? u.device.try(:created).strftime("%d-%m-%Y") : 'NOT FOUND'
          u_last_viewed_on = DateTime.strptime(UserAnalytic.where(user_id: u.id).order(id: 'desc').first.access_time,'%s').strftime("%d-%m-%Y")        
        rescue Exception => e
          u_first_registered_on = 'NOT FOUND'
          u_last_viewed_on = 'NOT FOUND'       
        end
                
        i = {
          name: u.try(:name),
          status: u.try(:active_status),
          mobile: u.try(:phone),
          email: u.try(:email),
          rating: u.try(:rating),
          passcode: u.try(:pass_code),
          first_registered_on: u_first_registered_on,
          last_viewed_on: u_last_viewed_on
        }  
        
        j << i  
        t = t+"name: #{u.try(:name)}, status: #{u.try(:active_status)}, mobile: #{u.try(:phone)}, email: #{u.try(:email)}, rating: #{u.try(:rating)}, passcode: #{u.try(:pass_code)}, first_registered_on: #{u_first_registered_on}, last_viewed_on: #{u_last_viewed_on} \n"  
      end
      
      vd.team_members = j
      vd.team_members_text = t
      if bidder
        vd.ports = bidder.buyer_port_names.join(',')
      end
      vd.preferences = bidder ? (bidder.try(:users_preferences_all_sub_categories).map {|a| a.name}).join(', ') : nil
      
      vd.save
    end
  end
end
# Monday Morning 11 AM
# To all registered buyers
# last week of the month
class AnalyticsBuyerReport::ExclusiveOfferLastWeek
  def initialize(user_ids=nil)
    if user_ids
      @users = User.find(user_ids)      
    else
      @users = User.buyers
    end
  end

  def users
    @users
  end

  def populate
    if (DateTime.now.strftime("%A").downcase == "wednesday") 
      users.each do |user|
        populate_single(user)
      end
    end
  end

  def populate_single(user)   
    # Preparing available offers data and prices 
    mm_price = {}
    possible_offers = user.user_available_bids_last_week
    possible_offers.each do |offer|
      puts "API ENDPOINT: https://api.mewamundy.com/api_v4/offerDetails/unauthshow/#{offer.id}"
      puts "HEADER: user_id:#{user.id}"
      
      # Fetch my offers from API, with relative pricing specific to the user
      begin
        res = %x[curl -H "user_id:#{user.id}" https://api.mewamundy.com/api_v4/offerDetails/unauthshow/#{offer.id}]
        response = JSON.parse(res)           
      rescue Exception => e
        response = nil
      end   
      
      Rails.logger.info "response: #{response}"
    
      # If API call success and data returned      
      offer_preference = offer.preference_name
      if offer_preference
        puts "FOR PREFERENCE: #{offer_preference} "
        begin
          if (response.class == Hash) && response["body"]["offer"]
            offer_detail = response["body"]["offer"]
            # Collect all the price relative_range_start, relative_range_end, relative_fix_price_amount in the price array
            prices = []
            if offer_detail["bid_type"] == "range_price"
              unless ['0','',nil,0].include?(offer_detail["relative_range_start"])                
                prices << {"#{offer_detail["bid_id"]}": offer_detail["relative_range_start"].try(:to_i), "id": offer_detail["bid_id"], "origin": offer_detail["origin"], "material_name": offer_detail["preference_name"], "price": offer_detail["relative_range_start"].try(:to_i), "material_image": preference_image(offer_detail["preference_name"]), "group_key": "#{offer_detail["preference_name"]}|#{offer_detail["origin"]}", "start_time": offer_detail["bid_start_on"], "end_time": offer_detail["bid_end_on"]}
              end
              unless ['0','',nil,0].include?(offer_detail["relative_range_end"])
                prices << {"#{offer_detail["bid_id"]}": offer_detail["relative_range_end"].try(:to_i), "id": offer_detail["bid_id"], "origin": offer_detail["origin"], "material_name": offer_detail["preference_name"], "price": offer_detail["relative_range_end"].try(:to_i), "material_image": preference_image(offer_detail["preference_name"]), "group_key": "#{offer_detail["preference_name"]}|#{offer_detail["origin"]}", "start_time": offer_detail["bid_start_on"], "end_time": offer_detail["bid_end_on"]}
              end  
            else
              unless ['0','',nil,0].include?(offer_detail["relative_fix_price_amount"])
                prices << {"#{offer_detail["bid_id"]}": offer_detail["relative_fix_price_amount"].try(:to_i), "id": offer_detail["bid_id"], "origin": offer_detail["origin"], "material_name": offer_detail["preference_name"], "price": offer_detail["relative_fix_price_amount"].try(:to_i), "material_image": preference_image(offer_detail["preference_name"]), "group_key": "#{offer_detail["preference_name"]}|#{offer_detail["origin"]}", "start_time": offer_detail["bid_start_on"], "end_time": offer_detail["bid_end_on"]} 
              end                
            end
          end          

          # Loop through all the prices and storing against preference
          prices.each do |q|
            if mm_price.key?(:"#{offer_preference}")
              mm_price.merge!({"#{offer_preference}": mm_price[:"#{offer_preference}"].push(q)})   
            else
              mm_price.merge!({"#{offer_preference}": [q]})  
            end      
          end    
        rescue Exception => e
          puts "Data not found user is not yet registered, and taking default price for the port."                              
        end  
        # rescue block end here, in case of exception, fall back value will be collected
      end
    end # Offers list loop end here  
    
    Rails.logger.info "------------------------------------------------------------------------------------------------------------------"
    Rails.logger.info "mm_price: #{mm_price}"
    Rails.logger.info "------------------------------------------------------------------------------------------------------------------"
    sorted_data = []
    mm_price.keys.each do |k|
      mp = mm_price[k]
      v = (mp.sort {|a,b| a[:price].to_i <=> b[:price].to_i})       
      sorted_data << v
    end
    Rails.logger.info "------------------------------------------------------------------------------------------------------------------"
    Rails.logger.info "sorted_data: #{sorted_data}"
    Rails.logger.info "------------------------------------------------------------------------------------------------------------------"

    all_offers = data_prepare(sorted_data) 
    dynamic_vars = {
      "user_name" => user.name, 
      "date_range" => "#{(Date.today - 7.days).to_s} to #{(Date.yesterday).to_s}",
      "offers" => all_offers
    }

    if all_offers.length > 0
      user_company = user.company
      # if (user_company && ((DateTime.now.cweek % 2) == 0) && (DateTime.now.strftime("%A").downcase == "wednesday"))  
      if user_company          
        company_type = user_company.try(:bussiness_type)
        count_threshold = 1000000000
        
        EmailHelper.construct_conditional_email("ExclusiveOfferLastWeekEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
      end
  
      Rails.logger.info "------------------------------------------------------------------------------------------------------------------"
      Rails.logger.info "dynamic_vars: #{dynamic_vars}"
      Rails.logger.info "------------------------------------------------------------------------------------------------------------------" 
    end

    return dynamic_vars
  end 
  
  
  def data_prepare(sorted_data)    
    a = []
    sorted_data.each do |sa|
      a << sa.group_by {|a| a[:group_key]}
    end

    b = []
    a.each do |i|
      k = i.keys
      # puts "k------------------#{k}"
      # puts "i------------------#{i}"
      # puts "k.first------------------#{k.first}"
      first_item = i["#{k.first}"].first
      c = {
        "material_name" => k.first.split('|').first,
        "material_image" => first_item[:material_image]
      }

      ic = []
      k.each do |ki|
        # puts "ki------------------#{ki}"
        inner_first_item = i["#{ki}"].first
        # puts "inner_first_item------------------#{inner_first_item}"

        ic << {"origin" => inner_first_item[:origin], "price" => inner_first_item[:price], "time_period" => "#{inner_first_item[:start_time].split(' ').first} to #{inner_first_item[:end_time].split(' ').first}"}
      end

      b << c.merge("inner_items" => ic)
    end

    Rails.logger.info b
    return b
  end

  def preference_image(material_name)
    preference = Preference.find_by(name: material_name)
    if preference
      # return "#{ENV['api_host']}/uploads/category_images/#{preference.image}"
      return "#{ENV['s3_base_url']}/category_images/#{preference.image}"
    else
      return ""
    end
  end

  protected
  def get_price(fix_price_amount, range_price_start, range_price_end)
    arr = []

    unless fix_price_amount.to_i <= 0 
      arr << fix_price_amount.to_i
    end

    unless range_price_start.to_i <= 0 
      arr << range_price_start.to_i
    end

    unless range_price_end.to_i <= 0 
      arr << range_price_end.to_i
    end        

    return arr.compact.sort.first
  end
end



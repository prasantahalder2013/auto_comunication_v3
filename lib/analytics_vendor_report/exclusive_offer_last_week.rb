# Monday Morning 11 AM
# To all registered buyers
# last week of the month
class AnalyticsVendorReport::ExclusiveOfferLastWeek
  def initialize(user_ids=nil)
    if user_ids
      @users = User.find(user_ids)      
    else
      @users = User.vendors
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
    start_time = (Date.today - 7.days).beginning_of_day.to_i
    end_time = (Date.today).beginning_of_day.to_i
    url = "#{Figaro.env.api_host}/vendor_api_v1/vendor_requirements_by_date?user_id=#{user.id}&start_date=#{start_time}&end_date=#{end_time}"
    puts "Calling API with URL: #{url}"
    res = `curl --max-time 30 --connect-timeout 10 -s '#{url}'`

    begin
      response = JSON.parse(res)
    rescue JSON::ParserError => e
      Rails.logger.error "[ExclusiveOfferLastWeek] JSON parse error for user #{user.id}: #{e.message}"
      return
    end

    Rails.logger.info "------------------------------------------------------------------response----------------------"
    Rails.logger.info response
    Rails.logger.info "------------------------------------------------------------------response----------------------"


    # Parsing requirement data list
    if (response.class == Hash) && response["body"]["requirement_list"]
      requirement_list = response["body"]["requirement_list"]
      
      requirement_list.each do |req_detail|
        # Collect all the price relative_range_start, relative_range_end, relative_fix_price_amount in the price array
        prices = []
        if req_detail["price_type"] == "range_price"
          unless ['0','',nil,0].include?(req_detail["range_start"])
            prices << {"#{req_detail["requirement_id"]}": req_detail["range_start"].try(:to_i), "id": req_detail["requirement_id"], "origin": req_detail["destination_port_region_name"], "material_name": req_detail["subcategory_name"], "price": req_detail["range_start"].try(:to_i), "material_image": req_detail["image"], "group_key": "#{req_detail["subcategory_name"]}|#{req_detail["destination_port_region_name"]}"}
          end
          unless ['0','',nil,0].include?(req_detail["range_end"])
            prices << {"#{req_detail["requirement_id"]}": req_detail["range_end"].try(:to_i), "id": req_detail["requirement_id"], "origin": req_detail["destination_port_region_name"], "material_name": req_detail["subcategory_name"], "price": req_detail["range_end"].try(:to_i), "material_image": req_detail["image"], "group_key": "#{req_detail["subcategory_name"]}|#{req_detail["destination_port_region_name"]}"}
          end 
        elsif req_detail["price_type"] == "open_price"
          unless ['0','',nil,0].include?(req_detail["minimum_val"])
            prices << {"#{req_detail["requirement_id"]}": req_detail["minimum_val"].try(:to_i), "id": req_detail["requirement_id"], "origin": req_detail["destination_port_region_name"], "material_name": req_detail["subcategory_name"], "price": req_detail["minimum_val"].try(:to_i), "material_image": req_detail["image"], "group_key": "#{req_detail["subcategory_name"]}|#{req_detail["destination_port_region_name"]}"}
          end                                 
        else
          unless ['0','',nil,0].include?(req_detail["fix_price_amount"])
            prices << {"#{req_detail["requirement_id"]}": req_detail["fix_price_amount"].try(:to_i), "id": req_detail["requirement_id"], "origin": req_detail["destination_port_region_name"], "material_name": req_detail["subcategory_name"], "price": req_detail["fix_price_amount"].try(:to_i), "material_image": req_detail["image"], "group_key": "#{req_detail["subcategory_name"]}|#{req_detail["destination_port_region_name"]}"}
          end                
        end  
              
        offer_preference = req_detail["subcategory_name"]
      
        # Loop through all the prices and storing against sub cats
        prices.each do |q|
          if mm_price.key?(:"#{offer_preference}")
            mm_price.merge!({"#{offer_preference}": mm_price[:"#{offer_preference}"].push(q)})   
          else
            mm_price.merge!({"#{offer_preference}": [q]})  
          end      
        end 
      end          
    end
    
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

    all_requirements = data_prepare(sorted_data) 
    dynamic_vars = {
      "user_name" => user.name, 
      "date_range" => "#{(Date.today - 7.days).to_s} to #{(Date.yesterday).to_s}",
      "offers" => all_requirements
    }

    if all_requirements.length > 0
      user_company = user.company
      # if (user_company && ((DateTime.now.cweek % 2) == 0) && (DateTime.now.strftime("%A").downcase == "wednesday"))  
      if user_company          
        company_type = user_company.try(:bussiness_type)
        count_threshold = 1000000000
        
        EmailHelper.construct_conditional_email("ExclusiveRequirementLastWeekEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)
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

        ic << {"origin" => inner_first_item[:origin], "price" => inner_first_item[:price]}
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



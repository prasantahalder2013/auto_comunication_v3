class PopulateAutoPriceDataVendor
  def self.prepare_data(user_ids=nil)
    # PriceNotification.delete_all
    PriceNotification.where(notification_type: "VENDOR_REQUIREMENTS_AVAILABLE").delete_all

    if user_ids
      @vendors = User.where(id: user_ids)
    else
      @vendors = User.vendors
    end

    @vendors.each do |vendor|
      # unless [nil, ""].include?(vendor.token)
        market_price = {}
        mm_price = {}
        country = vendor.country

        # Preparing market price for all the main categories/preferences like Aluminium, Copper etc
        # users_preferences_main_categories = vendor.vendor_preferences_main_categories
        users_preferences_main_categories = Preference.where(prefer_code: ['Al','cu','znPlt'])
        users_preferences_main_categories.each do |preference|
          if preference.lme_rate_simulation
            if market_price.key?(:"#{preference.name}")
              market_price.merge!({"#{preference.name}": [market_price[:"#{preference.name}"].push(preference.lme_rate_simulation.rate).sort.first]})
            else
              market_price.merge!({"#{preference.name}": [preference.lme_rate_simulation.rate]})
            end
          end
        end
        # End populating main category prices


        # In Production Live
        # https://api.mewamundy.com/vendor_api_v1/latest_requirement
        begin
          if vendor.token
            puts "Calling API with URL: https://api.mewamundy.com/vendor_api_v1/vendor_requirements?user_id=0"
            res = %x[curl -H "token:#{vendor.token}" --max-time 5 https://api.mewamundy.com/vendor_api_v1/vendor_requirements?user_id=0]
          else
            puts "Calling API with URL: https://api.mewamundy.com/vendor_api_v1/vendor_requirements?user_id=#{vendor.id}"
            res = %x[curl -H "token:#{vendor.token}" --max-time 5 https://api.mewamundy.com/vendor_api_v1/vendor_requirements?user_id=#{vendor.id}]
          end

          response = JSON.parse(res)
        rescue Exception => e
          response = nil
        end


        # Parsing requirement data list
        if (response.class == Hash) && response["body"]["requirement_list"]
          requirement_list = response["body"]["requirement_list"]

          requirement_list.each do |req_detail|
            # Collect all the price relative_range_start, relative_range_end, relative_fix_price_amount in the price array
            prices = []
            if req_detail["price_type"] == "range_price"
              unless ['0','',nil,0].include?(req_detail["range_start"])
                prices << req_detail["range_start"].try(:to_i)
              end
              unless ['0','',nil,0].include?(req_detail["range_end"])
                prices << req_detail["range_end"].try(:to_i)
              end
            elsif req_detail["price_type"] == "open_price"
              unless ['0','',nil,0].include?(req_detail["minimum_val"])
                prices << req_detail["minimum_val"].try(:to_i)
              end
            else
              unless ['0','',nil,0].include?(req_detail["fix_price_amount"])
                prices << req_detail["fix_price_amount"].try(:to_i)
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
        # Parsing requirement data list

        # Saving data to table price_notifications for further operation to this
        price_notification = PriceNotification.find_or_initialize_by(phone: vendor.phone)
        unless mm_price == {}
          price_notification.user_id = vendor.id
          price_notification.name = vendor.name
          price_notification.phone = vendor.phone
          price_notification.email = vendor.email
          price_notification.market_rates = market_price
          price_notification.offers_available = mm_price
          price_notification.msg_text_1 = "Post an Offer Now on MSC MetalMann.\nhttps://bit.ly/3hqaVjo"
          price_notification.country_code = country.code
          price_notification.country = country.name
          # price_notification.timezone = nil
          price_notification.country_code_number = country.country_code
          price_notification.currency_name = country.currency_name
          price_notification.currency_code = country.currency_code
          # price_notification.send_message_at = nil
          # price_notification.send_message_at_ms = nil
          price_notification.notification_type = "VENDOR_REQUIREMENTS_AVAILABLE"
          price_notification.save
        else
          # if price_notification.new_record? == false
          #   price_notification.destroy
          # end
          price_notification.destroy
        end

        puts "For buyer ================================ #{vendor.name}"
        puts "market_price ============================= #{market_price}"
        puts "mm_price ================================= #{mm_price}"

      # end
      # vendor token chacking
    end
    # loop through @vendors

    prepare_message
  end

  def self.prepare_message
    PriceNotification.where(notification_type: "VENDOR_REQUIREMENTS_AVAILABLE").each do |price_notification|
      if (price_notification.market_rates == {})
        price_notification.destroy
      elsif (price_notification.offers_available == {})
        price_notification.destroy
      else
        message = "Market Rate \n"
        # market_price > {"Troma": [1706], "Trump": [1734], "Tablet": [1705], "Tread ": [1733], "Taint/Tabor": [1788]}
        market_price_keys = price_notification.market_rates.keys.sort # [:Troma, :Trump, :Tablet, :"Tread ", :"Taint/Tabor"]
        market_rates = []
        market_price_keys.each do |k|
          message = message + " #{k.to_s} - USD #{price_notification.market_rates[k].first} \n\n"
          market_rates << {'product' => "#{k.to_s}", 'price' => "#{price_notification.market_rates[k].first}"}
        end

        message = message + "Requirements for your Origin Material with their FOB/FAS price in USD \n"
        # mm_price > {:Troma=>[1650, 1632, 1400], :Trump=>[1201, 1000], :"Birch Cliff"=>[5200], :"Shredded TT"=>[1030], :Utensils=>[1000], :"Tread "=>[1340]}
        mm_price_keys = price_notification.offers_available.keys.sort # [:Troma, :Trump, :"Birch Cliff", :"Shredded TT", :Utensils, :"Tread "]
        offer_rates = []
        mm_price_keys.each do |k|
          p_arr = price_notification.offers_available[k].compact.sort
          if p_arr.first == p_arr.last
            message = message + " #{k.to_s}: $ #{p_arr.first}\n"
            offer_rates << {'product' => "#{k.to_s}", 'price' => "#{p_arr.first}"}
          else
            message = message + " #{k.to_s}: $ #{p_arr.first} - #{p_arr.last}\n"
            offer_rates << {'product' => "#{k.to_s}", 'price' => "#{p_arr.first} - #{p_arr.last}"}
          end
        end

        message = message + "\n#{price_notification.msg_text_1}"

        puts "\nFor buyer ================================ #{price_notification.name} #{price_notification.phone}"
        puts message

        begin
          # Save the timezone
          zone_identifier = UserTimezoneCommunication.get_zone_identifier(price_notification.country)
          price_notification.timezone = zone_identifier
        rescue Exception => e
          price_notification.timezone = ""
        end

        # Just remove "&" as it creates problem in NEXMO
        price_notification.message_to_be_sent = message.tr('&', '')
        price_notification.save

        # New integration
        user = price_notification.user
        if user
          user_company = user.company
          company_type = user_company.try(:bussiness_type)
          count_threshold = 99999999
          dynamic_vars = {'market_rates' => market_rates, 'offer_rates' => offer_rates, 'user_name' => user.name}
          puts "=========================================================================================="
          puts dynamic_vars
          puts "=========================================================================================="
          # if (user_company && (["monday", "wednesday", "friday"].include?(DateTime.now.strftime("%A").downcase)))
          #   # SmsHelper.construct_conditional_sms("PriceNotificationSms", "SMS", "vendor", user, company_type, count_threshold, dynamic_vars)
          # else
          #   utzc = UserTimezoneCommunication.where(user_id: user.id, communication_identifier: "PriceNotificationSms", communication_type: "SMS", sent: false)
          #   utzc.destroy_all
          # end

          if (user_company && (["tuesday", "thursday", "saturday","monday", "wednesday", "friday"].include?(DateTime.now.strftime("%A").downcase)))
            EmailHelper.construct_conditional_email("PriceNotificationEmail", "Email", "vendor", user, company_type, count_threshold, dynamic_vars)

            whatsapp_dynamic_vars = [
              {
                "type": "text",
                "text": (offer_rates.map {|orts| "#{orts["product"]}: $ #{orts["price"]}"}).join(" | ")
              },
              {
                "type": "text",
                "text": (market_rates.map {|mr| "#{mr["product"]} - USD #{mr["price"]}"}).join(" | ")
              }
            ]
            button_1 = nil
            button_2 = nil
            WhatsappHelper.construct_conditional_whatsapp("PriceNotificationWhatsapp", "Whatsapp", "vendor", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
          else
            utzc = UserTimezoneCommunication.where(user_id: user.id, communication_identifier: "PriceNotificationEmail", communication_type: "EMAIL", sent: false)
            utzc.destroy_all
          end
        end

      end
    end
  end

end

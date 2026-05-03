class PopulateAutoPriceData
  def self.prepare_data(user_ids=nil)
    # PriceNotification.delete_all
    PriceNotification.where(notification_type: "BUYER_OFFERS_AVAILABLE").delete_all

    # @buyers = User.buyers
    if user_ids
      @buyers = User.where(id: user_ids)
    else
      @buyers = User.buyers
    end

    @buyers.each do |buyer|
      # unless [nil, ""].include?(buyer.token)
        market_price = {}
        mm_price = {}
        country = buyer.country
      if country && !buyer.is_facilitator_buyer?
        # Preparing available offers data and prices
        possible_offers = buyer.user_available_bids
        possible_offers.each do |offer|
          puts "API ENDPOINT: https://api.mewamundy.com/api_v4/offerDetails/unauthshow/#{offer.id}"
          puts "HEADER: user_id:#{buyer.id}"

          # Fetch my offers from API, with relative pricing specific to the user
          begin
            res = %x[curl -H "user_id:#{buyer.id}" --max-time 5 https://api.mewamundy.com/api_v4/offerDetails/unauthshow/#{offer.id}]
            response = JSON.parse(res)
          rescue Exception => e
            response = nil
          end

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
                    prices << offer_detail["relative_range_start"].try(:to_i)
                  end
                  unless ['0','',nil,0].include?(offer_detail["relative_range_end"])
                    prices << offer_detail["relative_range_end"].try(:to_i)
                  end
                else
                  unless ['0','',nil,0].include?(offer_detail["relative_fix_price_amount"])
                    prices << offer_detail["relative_fix_price_amount"].try(:to_i)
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

        # Preparing market price for all the main categories/preferences like Aluminium, Copper etc
        # users_preferences_main_categories = buyer.users_preferences_main_categories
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

        # Saving data to table price_notifications for further operation to this
        price_notification = PriceNotification.find_or_initialize_by(phone: buyer.phone)
        unless mm_price == {}
          price_notification.user_id = buyer.id
          price_notification.name = buyer.name
          price_notification.phone = buyer.phone
          price_notification.email = buyer.email
          price_notification.market_rates = market_price
          price_notification.offers_available = mm_price
          price_notification.msg_text_1 = "Buy Now on The MetalMann.\nhttps://bit.ly/2N1vwMX"
          price_notification.country_code = country.code
          price_notification.country = country.name
          # price_notification.timezone = nil
          price_notification.country_code_number = country.country_code
          price_notification.currency_name = country.currency_name
          price_notification.currency_code = country.currency_code
          # price_notification.send_message_at = nil
          # price_notification.send_message_at_ms = nil
          price_notification.notification_type = "BUYER_OFFERS_AVAILABLE"
          price_notification.save
        else
          # price_notification = PriceNotification.find_by(user_id: buyer.id)
          # price_notification.destroy if price_notification
          price_notification.destroy
        end


        puts "For buyer ID ================================ #{buyer.id}"
        puts "For buyer ================================ #{buyer.name}"
        puts "For buyer phone ================================ #{buyer.phone}"
        puts "market_price ============================= #{market_price}"
        puts "mm_price ================================= #{mm_price}"
      end
    end # Buyers list loop end here

    prepare_message
  end

  def self.prepare_message
    PriceNotification.where(notification_type: "BUYER_OFFERS_AVAILABLE").each do |price_notification|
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

        message = message + "Offers Availabe for you \n"
        # mm_price > {:Troma=>[1650, 1632, 1400], :Trump=>[1201, 1000], :"Birch Cliff"=>[5200], :"Shredded TT"=>[1030], :Utensils=>[1000], :"Tread "=>[1340]}
        mm_price_keys = price_notification.offers_available.keys.sort # [:Troma, :Trump, :"Birch Cliff", :"Shredded TT", :Utensils, :"Tread "]
        offer_rates = []
        mm_price_keys.each do |k|
          p_arr = price_notification.offers_available[k].compact.sort_by(&:to_i)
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

        # Save the timezone
        zone_identifier = UserTimezoneCommunication.get_zone_identifier(price_notification.country)
        price_notification.timezone = zone_identifier
        # Just remove "&" as it creates problem in NEXMO
        price_notification.message_to_be_sent = message.tr('&', '')
        price_notification.save


        # New integration
        user = price_notification.user
        if user && !user.is_facilitator_buyer?
          user_company = user.company
          company_type = user_company.try(:bussiness_type)
          count_threshold = 99999999
          dynamic_vars = {'market_rates' => market_rates, 'offer_rates' => offer_rates, 'user_name' => user.name}
          country = Country.find(user.country_id)

          # Find facilitator
          # select fb.customer_id as buyer_id, b.id as buyer_company_id, b.name as buyer_company_name,
          # fb.facilitator_id as facilitator_id,f.id as facilitator_company_id, f.name facilitator_company_name
          # from facilitator_buyer fb
          # join companies b on b.id = fb.customer_company_id
          # join companies f on f.id = fb.facilitator_company_id
          # where fb.customer_id={buyer_user_id} and fb.is_confirmed="confirmed";
          facilitator_reference = FacilitatorBuyer.select("facilitator_buyer.facilitator_id AS facilitator_id, facilitator_buyer.customer_id AS buyer_id, b.id AS buyer_company_id, b.name AS buyer_company_name").joins("JOIN companies AS b ON b.id = facilitator_buyer.customer_company_id JOIN companies AS f ON f.id = facilitator_buyer.facilitator_company_id").where("facilitator_buyer.customer_id = ? AND facilitator_buyer.is_confirmed = ?", user.id, "confirmed").first

          # if (user_company && (["monday", "wednesday", "friday"].include?(DateTime.now.strftime("%A").downcase)))
          #   # SmsHelper.construct_conditional_sms("PriceNotificationSms", "SMS", "buyer", user, company_type, count_threshold, dynamic_vars)
          # else
          #   utzc = UserTimezoneCommunication.where(user_id: user.id, communication_identifier: "PriceNotificationSms", communication_type: "SMS", sent: false)
          #   utzc.destroy_all
          # end
          #
          # if (user_company && (["tuesday", "thursday", "saturday"].include?(DateTime.now.strftime("%A").downcase)))
          #   EmailHelper.construct_conditional_email("PriceNotificationEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)
          # else
          #   utzc = UserTimezoneCommunication.where(user_id: user.id, communication_identifier: "PriceNotificationEmail", communication_type: "EMAIL", sent: false)
          #   utzc.destroy_all
          # end

          if (user_company && (["monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"].include?(DateTime.now.strftime("%A").downcase)))
            EmailHelper.construct_conditional_email("PriceNotificationEmail", "Email", "buyer", user, company_type, count_threshold, dynamic_vars)

            facilitator_user = nil
            if facilitator_reference
              facilitator_user = User.find(facilitator_reference.facilitator_id)
            end

            if facilitator_user && facilitator_reference
              whatsapp_dynamic_vars = [
                {
                  "type": "text",
                  "text": facilitator_reference.buyer_company_name
                },
                {
                  "type": "text",
                  "text": (offer_rates.map {|orts| "#{orts["product"]}: $ #{orts["price"]}"}).join(" | ")
                },
                {
                  "type": "text",
                  "text": (market_rates.map {|mr| "#{mr["product"]} - USD #{mr["price"]}"}).join(" | ")
                }
              ]
              button_1 = "offers/invitee_companies"
              button_2 = nil
              WhatsappHelper.construct_conditional_whatsapp("FacilitatorPriceNotificationWhatsapp", "Whatsapp", "buyer", facilitator_user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
            end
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
            WhatsappHelper.construct_conditional_whatsapp("PriceNotificationWhatsapp", "Whatsapp", "buyer", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
          else
            utzc = UserTimezoneCommunication.where(user_id: user.id, communication_identifier: "PriceNotificationEmail", communication_type: "EMAIL", sent: false)
            utzc.destroy_all
          end
        end

      end
    end
  end
end

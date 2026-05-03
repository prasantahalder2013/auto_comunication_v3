class DiwaliWhatsapp
  def self.buyer
    users = User.buyers

    users.each do |user|
      country = user.country
      phone_number = user.phone.delete("+").delete("-")
      if country
        begin
          zone_identifier = UserTimezoneCommunication.get_zone_identifier(country.name)
        rescue Exception => e
          zone_identifier = "Asia/Kolkata"
        end      

        curl_body = {
          "messaging_product": "whatsapp",
          "recipient_type": "individual",
          "to": phone_number,
          "type": "template",
          "template": {
            "name": "diwali_wish",
            "language": {
              "code": "en"
            },
            "components": [
              {
                "type": "HEADER",
                "parameters": [
                  {
                    "type": "image",
                    "image":{
                        "link": "https://themetalmann.com/images/Diwali_2025_v2b.jpg"
                    }
                  }                 
                ]
              },
              {
                "type": "body",
                "parameters": [
                  {
                    "type": "text",
                    "text": user.name
                  }
                ]
              }
            ]
          }
        }
        
  
        user_timezone_communication = UserTimezoneCommunication.new
        user_timezone_communication.communication_type = "WHATSAPP"
        user_timezone_communication.name = user.name
        user_timezone_communication.business_type = "import"
        user_timezone_communication.user_id = user.id
        user_timezone_communication.message = curl_body.to_json
        user_timezone_communication.phone = phone_number
        user_timezone_communication.country = country.name
        user_timezone_communication.country_code = country.country_code
        user_timezone_communication.timezone = zone_identifier
        user_timezone_communication.notification_time = 11
        user_timezone_communication.send_with_other = true   
        user_timezone_communication.save     
      end
    end
  end

  def self.vendor
    users = User.vendors

    users.each do |user|
      country = user.country
      phone_number = user.phone.delete("+").delete("-")
      if country
        begin
          zone_identifier = UserTimezoneCommunication.get_zone_identifier(country.name)
        rescue Exception => e
          zone_identifier = "Asia/Kolkata"
        end      

        curl_body = {
          "messaging_product": "whatsapp",
          "recipient_type": "individual",
          "to": phone_number,
          "type": "template",
          "template": {
            "name": "diwali_wish",
            "language": {
              "code": "en"
            },
            "components": [
              {
                "type": "HEADER",
                "parameters": [
                  {
                    "type": "image",
                    "image":{
                        "link": "https://themetalmann.com/images/Diwali_2025_v2b.jpg"
                    }
                  }                 
                ]
              },
              {
                "type": "body",
                "parameters": [
                  {
                    "type": "text",
                    "text": user.name
                  }
                ]
              }
            ]
          }
        }
        
  
        user_timezone_communication = UserTimezoneCommunication.new
        user_timezone_communication.communication_type = "WHATSAPP"
        user_timezone_communication.name = user.name
        user_timezone_communication.business_type = "export"
        user_timezone_communication.user_id = user.id
        user_timezone_communication.message = curl_body.to_json
        user_timezone_communication.phone = phone_number
        user_timezone_communication.country = country.name
        user_timezone_communication.country_code = country.country_code
        user_timezone_communication.timezone = zone_identifier
        user_timezone_communication.notification_time = 11
        user_timezone_communication.send_with_other = true   
        user_timezone_communication.save     
      end
    end    
  end  
end
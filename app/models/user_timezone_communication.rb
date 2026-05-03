class UserTimezoneCommunication < ApplicationRecord
  def self.get_zone_identifier(country_name)
    country_code = IsoCountryCodes.search_by_name(country_name).try(:first).try(:alpha2)
    c = TZInfo::Country.get(country_code)
    # zi = c.zone_info.first
    # zone_identifier = zi.identifier
    
    time_zones = TZInfo::Timezone.all.map {|z| z.identifier}
    zone_identifiers = c.zone_info.map {|i| i.identifier} 
    
    zi = time_zones & zone_identifiers
    if zi.first
      zone_identifier = zi.first 
    else
      if ["Bahrain", "United Arab Emirates", "Oman", "Cyprus", "Saudi Arabia"].include?(country_name)
        zone_identifier = "Asia/Muscat"
      elsif ["Ecuador"].include?(country_name)
        zone_identifier = "America/Mexico_City"
      end
    end 
    
    return zone_identifier   
  end
  
  def self.get_country_code(country_name)
    country_code = IsoCountryCodes.search_by_name(country_name).try(:first).try(:alpha2)
    
    return country_code
  end
end

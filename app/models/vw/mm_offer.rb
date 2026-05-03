class Vw::MmOffer < ApplicationRecord
  self.primary_key = "id"

  def self.user_offer_details(user_id, offer_id)
    # Fetch my offers from API, with relative pricing specific to the user
    Rails.logger.info "API ENDPOINT: #{ENV['api_host']}/api_v4/offerDetails/unauthshow/#{offer_id}"
    Rails.logger.info "HEADER: user_id:#{user_id}"

    begin
      res = %x[curl -H "user_id:#{user_id}" #{ENV['api_host']}/api_v4/offerDetails/unauthshow/#{offer_id}]
      @api_offer_details = JSON.parse(res)["body"]["offer"]
    rescue Exception => e
      @api_offer_details = nil
    end

    Rails.logger.info @api_offer_details

    return @api_offer_details
  end

  def self.vendor_offer_details(user_id, offer_id)
    # Fetch my offers from API, with relative pricing specific to the user
    Rails.logger.info "API ENDPOINT: #{ENV['api_host']}/vendor_api_v1/offers/offerUnauthshow/#{offer_id}"
    Rails.logger.info "HEADER: user_id:#{user_id}"

    begin
      res = %x[curl -H "user_id:#{user_id}" -H "token:#{user_id}" #{ENV['api_host']}/vendor_api_v1/offers/offerUnauthshow/#{offer_id}]
      @api_offer_details = JSON.parse(res)["body"]["show_offer_details"]
    rescue Exception => e
      @api_offer_details = nil
    end

    Rails.logger.info @api_offer_details

    return @api_offer_details
  end


  def self.negotiation_price_to_buyer_from_vendor(buyer_id, vendor_id, offer_id, base_price)
    buyer_offer_detail = self.user_offer_details(buyer_id, offer_id)
    # vendor_offer_detail = self.vendor_offer_details(vendor_id, offer_id)
    buyer_user = User.find(buyer_id)
    # vendor_user = User.find(vendor_id)
    buyer_company = buyer_user.company
    # vendor_company = vendor_user.company
    buyer_port_id = buyer_user.buyer_port_ids.first
    # vendor_port_id = vendor_user.vendor_port_ids.first
    margin = 0
    rp = 0

    (buyer_offer_detail["destination_ports_relative_price"] || []).each do |region_rp|
      (region_rp["port_list"] || []).each do |port_rp|
        if port_rp["port_id"].try(:to_f) == buyer_port_id.try(:to_f)
          margin = port_rp["margin"].try(:to_f)
          rp = port_rp["relative_price"].try(:to_f)
        end
      end
    end

    price_with_margin_and_rp = base_price + margin + rp

    return price_with_margin_and_rp
  end

  def self.negotiation_price_to_vendor_from_buyer(buyer_id, vendor_id, offer_id, base_price)
    # buyer_offer_detail = self.user_offer_details(buyer_id, offer_id)
    vendor_offer_detail = self.vendor_offer_details(vendor_id, offer_id)
    buyer_user = User.find(buyer_id)
    # vendor_user = User.find(vendor_id)
    buyer_company = buyer_user.company
    # vendor_company = vendor_user.company
    buyer_port_id = buyer_user.buyer_port_ids.first
    # vendor_port_id = vendor_user.vendor_port_ids.first
    margin = 0
    rp = 0

    (vendor_offer_detail["destination_ports_relative_price"] || []).each do |region_rp|
      (region_rp["port_list"] || []).each do |port_rp|
        if port_rp["port_id"].try(:to_i) == buyer_port_id.try(:to_i)
          margin = port_rp["margin"].try(:to_i)
          rp = port_rp["relative_price"].try(:to_i)
        end
      end
    end

    price_with_margin_and_rp = base_price - (margin + rp)

    return price_with_margin_and_rp
  end
end

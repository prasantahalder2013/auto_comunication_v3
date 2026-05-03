class TmVendor::UpdateLoadByDatePlanningWhatsapp
  # FOB specific communication class
  INCO_TERM = ['FOB', 'FAS', 'EXW']

  def self.populate
    V::UpdateLoadByDatePlanningWhatsapp.where(vendor_inco_val: INCO_TERM).each do |shipment|
      company = Company.find(shipment.vendor_company_id)
      company.users.each do |user|
        user_company = company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000

        if (user_company)
          whatsapp_dynamic_vars = [
            {
              "type": "text",
              "text": (shipment.vendorside_container_series || shipment.vendorside_container_number)  # Container reference (PR100)
            },
            {
              "type": "text",
              "text": (shipment.container_size || 0).to_s  # Container size (10)
            },
            {
              "type": "text",
              "text": shipment.vendorside_contract_number || ''  # Contract number (CN001)
            },
            {
              "type": "text",
              "text": (shipment.bid_quantity || 0).to_s  # Quantity in MT (10)
            },
            {
              "type": "text",
              "text": (shipment.material || '').upcase  # Material name (IRON)
            },
            {
              "type": "text",
              "text": (shipment.vendorside_price_perMT || 0).to_s  # Price per MT (100)
            }
          ]
          button_1 = "uploadshipmentdetails&container_id=#{shipment.container_id}&transaction_id=#{shipment.transaction_id}&purchasecontract_id=#{shipment.pc_id}&type=#{company_type}&status=#{shipment.container_status}&incoterms=#{INCO_TERM.first}"
          button_2 = nil
          WhatsappHelper.construct_conditional_whatsapp("UpdateLoadByDatePlanningWhatsapp", "Whatsapp", "vendor", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
        end
      end
    end
  end
end

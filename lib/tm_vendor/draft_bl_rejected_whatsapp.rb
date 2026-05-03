class TmVendor::DraftBLRejectedWhatsapp
  # CIF specific communication class
   INCO_TERM = ['CIF', 'CFR']

  def self.populate
    V::DraftBLRejectedWhatsapp.where(vendor_inco_val: INCO_TERM).each do |shipment|
      company = Company.find(shipment.vendor_company_id)
      company.users.each do |user|
        user_company = company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000

        # Transaction Update : Draft BL Rejected
        # Draft BL BL001 for Purchase Contract pcn001 has been rejected. Your sale of 10 MT iron at USD 100 per MT CIF india.
        #
        # Template parameters (in order):
        # 1. Draft BL number (BL001)
        # 2. Purchase Contract number (pcn001)
        # 3. Quantity in MT (10)
        # 4. Material name (iron)
        # 5. Price per MT (100)
        # 6. Port name (india)

        if (user_company)
          whatsapp_dynamic_vars = [
            {
              "type": "text",
              "text": shipment.vendorside_bill_of_loading_number.to_s || ''
            },
            {
              "type": "text",
              "text": shipment.vendorside_contract_number || ''
            },
            {
              "type": "text",
              "text": (shipment.bid_quantity || 0).to_s
            },
            {
              "type": "text",
              "text": (shipment.material || '').downcase
            },
            {
              "type": "text",
              "text": (shipment.vendorside_price_perMT || 0).to_s
            },
            {
              "type": "text",
              "text": (shipment.port_name || '').downcase
            }
          ]
          button_1 = "uploaddraftbl&container_id=#{shipment.container_id}&transaction_id=#{shipment.transaction_id}&purchasecontract_id=#{shipment.pc_id}&type=#{company_type}&purchasecontract_number=#{shipment.vendorside_contract_number}"
          button_2 = nil
          WhatsappHelper.construct_conditional_whatsapp("DraftBLRejectedWhatsapp", "Whatsapp", "vendor", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
        end
      end
    end
  end
end

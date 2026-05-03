class TmVendor::UpdateDraftBLWhatsapp
  # CIF specific communication class
   INCO_TERM = ['CIF', 'CFR']

  def self.populate
    V::UpdateDraftBLWhatsapp.where(vendor_inco_val: INCO_TERM).each do |shipment|
      company = Company.find(shipment.vendor_company_id)
      company.users.each do |user|
        user_company = company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000

        # Transaction Update : Awaiting Draft BL
        # Please update the Draft BL for your sale of 10 MT of Iron at USD 100 per MT CIF India.
        # Container Details: 10/10 FCL
        #
        # Template parameters (in order):
        # 1. Quantity in MT (10)
        # 2. Container details (10/10)
        # 3. Material name (Iron)
        # 4. Price per MT (100)
        # 5. Port name (India)

        if (user_company)
          whatsapp_dynamic_vars = [
            {
              "type": "text",
              "text": shipment.bid_quantity.to_s  # Quantity (10)
            },
            {
              "type": "text",
              "text": "#{shipment.quantity_per_container}/#{shipment.container_size}"  # Container details (10/10)
            },
            {
              "type": "text",
              "text": shipment.material.capitalize  # Material name (Iron)
            },
            {
              "type": "text",
              "text": shipment.vendorside_price_perMT.to_s  # Price per MT (100)
            },
            {
              "type": "text",
              "text": shipment.port_name.capitalize  # Port name (India)
            }
          ]
          button_1 = "uploaddraftbl&container_id=#{shipment.container_id}&transaction_id=#{shipment.transaction_id}&purchasecontract_id=#{shipment.pc_id}&type=#{company_type}&purchasecontract_number=#{shipment.vendorside_contract_number}"
          button_2 = nil
          WhatsappHelper.construct_conditional_whatsapp("UpdateDraftBLWhatsapp", "Whatsapp", "vendor", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
        end
      end
    end
  end
end

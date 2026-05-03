class TmVendor::UpdateShipmentDetailsWhatsapp
  # CIF specific communication class
   INCO_TERM = ['CIF', 'CFR']

  def self.populate
    V::UpdateShipmentDetailsWhatsapp.where(vendor_inco_val: INCO_TERM).each do |shipment|
      company = Company.find(shipment.vendor_company_id)
      company.users.each do |user|
        user_company = company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000

        if (user_company)
          whatsapp_dynamic_vars = [
            {
              "type": "text",
              "text": (shipment.quantity_per_container || 0).to_s
            },
            {
              "type": "text",
              "text": (shipment.container_size || 0).to_s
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
              "text": (shipment.material || '')
            },
            {
              "type": "text",
              "text": (shipment.vendorside_price_perMT || 0).to_s
            },
            {
              "type": "text",
              "text": (shipment.port_name || '')
            }
          ]
          button_1 = "updateshipmentdetails&transaction_id=#{shipment.transaction_id}&purchasecontract_id=#{shipment.pc_id}"
          button_2 = nil
          WhatsappHelper.construct_conditional_whatsapp("UpdateShipmentDetailsWhatsapp", "Whatsapp", "vendor", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
        end
      end
    end
  end
end

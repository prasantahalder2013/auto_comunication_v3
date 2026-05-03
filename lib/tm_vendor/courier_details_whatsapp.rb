class TmVendor::CourierDetailsWhatsapp
  # CIF specific communication class
   INCO_TERM = ['CIF', 'CFR']

  def self.populate
    V::CourierDetailsWhatsapp.where(vendor_inco_val: INCO_TERM).each do |shipment|
      company = Company.find(shipment.vendor_company_id)
      company.users.each do |user|
        user_company = company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000

        # Transaction Update : Awaiting Courier Details
        # Please update the courier details.
        #
        # Template parameters (in order):
        # 1. Quantity (100)
        # 2. Date (today)
        # 3. Invoice number (INV001)
        # 4. BL number (BL001)

        if (user_company)
          whatsapp_dynamic_vars = [
            {
              "type": "text",
              "text": (shipment.bid_quantity || 0).to_s  # Quantity (100)
            },
            {
              "type": "text",
              "text": "today"  # Date (today)
            },
            {
              "type": "text",
              "text": shipment.vendorside_invoice_number || ''  # Invoice number (INV001)
            },
            {
              "type": "text",
              "text": shipment.vendorside_bill_of_loading_number || ''  # BL number (BL001)
            }
          ]
          button_1 = "updatecourierdetails&container_id=#{shipment.container_id}&transaction_id=#{shipment.transaction_id}&purchase_id=#{shipment.purchase_id}&type=#{company_type}&status=#{shipment.container_status}&purchasecontract_id=#{shipment.purchasecontract_id}&incoterms=#{INCO_TERM.first}&container_status=#{shipment.container_status}"
          button_2 = nil
          WhatsappHelper.construct_conditional_whatsapp("courierdetailswhatsapp_v1", "Whatsapp", "vendor", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
        end
      end
    end
  end
end

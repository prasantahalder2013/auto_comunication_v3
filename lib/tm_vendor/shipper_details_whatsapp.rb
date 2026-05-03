class TmVendor::ShipperDetailsWhatsapp
  # FOB specific communication class
  INCO_TERM = ['FOB', 'FAS', 'EXW']

  def self.populate
    V::ShipperDetailsWhatsapp.where(vendor_inco_val: INCO_TERM).each do |shipment|
      company = Company.find(shipment.vendor_company_id)
      company.users.each do |user|
        user_company = company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000

        # [13/07/25, 2:24:13 PM] Metalmann International FZE: Transaction Update : Shipment Booked
        # [13/07/25, 2:24:13 PM] Metalmann International FZE: Metalmann has booked PR100/10 containers to load material,
        # related to Purchase Contract CN001 - your sale of 10 MT IRON at USD 100 per MT FOB.
        # Please coordinate with the Shipping Agent for loading:
        # 10
        # CN001
        # 10
        # IRON
        #
        # Template parameters (in order):
        # 1. Container reference (PR100)
        # 2. Container size (10)
        # 3. Contract number (CN001)
        # 4. Quantity in MT (10)
        # 5. Material name (IRON)
        # 6. Price per MT (100)
        # 7. Container size repeat (10)
        # 8. Contract number repeat (CN001)
        # 9. Quantity repeat (10)
        # 10. Material name repeat (IRON)

        if (user_company)
          whatsapp_dynamic_vars = [
            {
              "type": "text",
              "text": (shipment.vendorside_container_series || shipment.vendorside_container_number)  # Container reference (PR100)
            },
            {
              "type": "text",
              "text": shipment.container_size.to_s  # Container size (10)
            },
            {
              "type": "text",
              "text": shipment.vendorside_contract_number  # Contract number (CN001)
            },
            {
              "type": "text",
              "text": shipment.bid_quantity.to_s  # Quantity in MT (10)
            },
            {
              "type": "text",
              "text": (shipment.material || '').upcase  # Material name (IRON)
            },
            {
              "type": "text",
              "text": shipment.vendorside_price_perMT.to_s  # Price per MT (100)
            },
            {
              "type": "text",
              "text": shipment.container_size.to_s  # Container size repeat (10)
            },
            {
              "type": "text",
              "text": shipment.vendorside_contract_number  # Contract number repeat (CN001)
            },
            {
              "type": "text",
              "text": shipment.bid_quantity.to_s  # Quantity repeat (10)
            },
            {
              "type": "text",
              "text": (shipment.material || '').upcase  # Material name repeat (IRON)
            }
          ]
          button_1 = "uploadshipmentdetails&container_id=#{shipment.container_id}&transaction_id=#{shipment.transaction_id}&purchasecontract_id=#{shipment.pc_id}&type=#{shipment.bussiness_type}&status=#{shipment.container_status}&incoterms=#{INCO_TERM.first}"
          button_2 = nil
          WhatsappHelper.construct_conditional_whatsapp("ShipperDetailsWhatsapp", "Whatsapp", "vendor", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
        end
      end
    end
  end
end

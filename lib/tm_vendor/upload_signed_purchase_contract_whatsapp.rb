class TmVendor::UploadSignedPurchaseContractWhatsapp
  # CIF specific communication class
  INCO_TERM = ['CIF', 'CFR']

  def self.populate
    V::UploadSignedPurchaseContractWhatsapp.where(vendor_inco_val: INCO_TERM).each do |shipment|
      company = Company.find(shipment.vendor_company_id)
      company.users.each do |user|
        user_company = company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000

        # [12/07/25, 1:22:40 AM] Metalmann International FZE: Transaction Update : Upload Signed Purchase Contract
        # [12/07/25, 1:22:40 AM] Metalmann International FZE: Please upload the Signed Purchase Contract INV001 for your sale of
        # 10 MT Iron at USD 100 per MT CIF BA001 on MSC Metalmann. Ensure that the signed copy has your company seal and is in
        # clear, readable format.
        #
        # Template parameters (in order):
        # 1. Purchase Contract number (INV001)
        # 2. Quantity in MT (10)
        # 3. Material name (Iron)
        # 4. Price per MT (100)
        # 5. Port/Location code (BA001)

        if (user_company)
          whatsapp_dynamic_vars = [
            {
              "type": "text",
              "text": shipment.vendorside_contract_number  # Purchase Contract number (INV001)
            },
            {
              "type": "text",
              "text": shipment.bid_quantity.to_s  # Quantity in MT (10)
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
              "text": shipment.port_name  # Port/Location code (BA001)
            }
          ]
          button_1 = "uploadsignedpurchasecontract&transaction_id=#{shipment.transaction_id}&purchasecontract_id=#{shipment.pc_id}"
          button_2 = nil
          WhatsappHelper.construct_conditional_whatsapp("UploadSignedPurchaseContractWhatsapp", "Whatsapp", "vendor", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
        end
      end
    end
  end
end

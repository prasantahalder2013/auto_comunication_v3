class TmVendor::FinalPaymentAcknowledgementPendingWhatsapp
  # CIF specific communication class
   INCO_TERM = ['CIF', 'CFR']

  def self.populate
    V::FinalPaymentAcknowledgementPendingWhatsapp.where(vendor_inco_val: INCO_TERM).each do |payment|
      company = Company.find(payment.vendor_company_id)
      company.users.each do |user|
        user_company = company
        company_type = user_company.try(:bussiness_type)
        count_threshold = 100000000

        # [12/07/25, 1:06:48 AM] Metalmann International FZE: Transaction Update : Final Payment Acknowledgement
        # [12/07/25, 1:06:48 AM] Metalmann International FZE: Final payment of USD 100 has been paid to you on today
        # towards your invoice inv001 for 100 MT of iron under p001. Kindly acknowledge its receipt on MSC Metalmann.
        #
        # Template parameters (in order):
        # 1. Payment amount (100)
        # 2. Payment date (today)
        # 3. Invoice number (inv001)
        # 4. Quantity in MT (100)
        # 5. Material name (iron)
        # 6. Purchase contract number (p001)

        if (user_company)
          whatsapp_dynamic_vars = [
            {
              "type": "text",
              "text": (payment.vendorside_final_payment_amount || 0).to_s  # Payment amount (100)
            },
            {
              "type": "text",
              "text": payment.vendorside_paid_date || "today"  # Payment date (today)
            },
            {
              "type": "text",
              "text": payment.vendorside_invoice_number || ''  # Invoice number (inv001)
            },
            {
              "type": "text",
              "text": (payment.bid_quantity || 0).to_s  # Quantity in MT (100)
            },
            {
              "type": "text",
              "text": (payment.material || '').downcase  # Material name in lowercase (iron)
            },
            {
              "type": "text",
              "text": payment.vendorside_contract_number || ''  # Purchase contract number (p001)
            }
          ]
          button_1 = "finalpaymentacknowledgement&container_id=#{payment.container_id}&transaction_id=#{payment.transaction_id}&invoice_id=#{payment.vendorside_invoice_id}"
          button_2 = nil
          WhatsappHelper.construct_conditional_whatsapp("FinalPaymentAcknowledgementPendingWhatsapp", "Whatsapp", "vendor", user, company_type, count_threshold, whatsapp_dynamic_vars, button_1, button_2)
        end
      end
    end
  end
end

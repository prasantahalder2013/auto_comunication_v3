class Report::FinalInvoicePaymentPendingDetail
  def self.perform
    puts "performing FinalInvoicePaymentPendingDetail Email,SMS,Push job."

    FinalInvoicePaymentPendingDetailReport.destroy_all

    sql = <<-SQL
    SELECT sc.id,
    sc.created as sales_date,
    shippings.date_of_arrival as date_of_arrival,
    DATEDIFF(CURDATE(), shippings.date_of_arrival) AS number_of_days_since_eta_has_passed,
    comp.name AS company_name,
    comp.id AS company_id,
    sc.contract_number,
    preferences.name AS material,
    users_bids.bid_amount + users_bids.margin + transactions.relative_price AS sale_price,
    ic.loaded_metal_weight AS loaded_net_quantity,
    ic.container_series,
    ic.container_number,
    i.invoice_number,
    "Fina Invoice Amount" as fina_invoice_amount,
    "Advance Amount Recevied" as advance_amount_recevied,
    "Final Invoice Amount Received" as final_invoice_amount_received,
    "Balance Final Invoice Amount" as balance_final_invoice_amount,
    users.token as user_token,
    transactions.id as transaction_id,
    i.id as invoices_id
    FROM sales_contracts sc
    LEFT JOIN transactions ON transactions.id = sc.transaction_id
    LEFT JOIN users_bids ON users_bids.id = transactions.users_bid_id
    LEFT JOIN users ON users.id = users_bids.user_id
    INNER JOIN companies comp ON comp.id = transactions.company_id
    LEFT JOIN bids ON bids.id = users_bids.bid_id
    LEFT JOIN invoices i ON i.transaction_id = transactions.id
    LEFT JOIN shippings ON i.id = shippings.invoice_id
    LEFT JOIN shipping_companies ON shipping_companies.id = shippings.shipping_company_id
    LEFT JOIN invoice_containers ic on ic.invoice_id = shippings.invoice_id
    LEFT JOIN companies vcomp ON vcomp.id = bids.company_id
    LEFT JOIN countries vcon ON vcon.id = vcomp.country_id
    LEFT JOIN packages ON packages.id = bids.package_id
    LEFT JOIN ports ON packages.port_id = ports.id
    LEFT JOIN regions ON packages.origin_id = regions.id
    LEFT JOIN preferences ON preferences.id = bids.prefference_id
    where IFNULL(ic.loaded_metal_weight,0)>0
    and sc.approve != '2'
    and IFNULL(ic.loaded_metal_weight,0) !=0
    and IFNULL(ic.container_number,'')!=''
    and DATE_ADD(shippings.date_of_arrival,INTERVAL 3 DAY) < NOW()
    ORDER BY sc.created DESC;
    SQL

    records_array = SalesContract.find_by_sql(sql)

    records_array.each do |r|
      invoices_id = r.invoices_id
      user_token = r.user_token
      Rails.logger.info "token:#{user_token}"
      Rails.logger.info "https://api.mewamundy.com/api_v4/payment/invoice_payment/#{invoices_id}"
      url = "https://api.mewamundy.com/api_v4/payment/invoice_payment/#{invoices_id}"
      res = %x[curl -H token:#{user_token} #{url}]
      res_json = JSON.parse(res)

      begin
        # if (res_json["body"]["invoice_details"]["invoice_amount"].to_f - res_json["body"]["invoice_details"]["total_paid"].to_f) > 100
        if res_json["body"]["invoice_details"]["balance_payment"].to_f > 100
          FinalInvoicePaymentPendingDetailReport.create(
            sales_date: r.sales_date,
            date_of_arrival: r.date_of_arrival,
            number_of_days_since_eta_has_passed: r.number_of_days_since_eta_has_passed,
            company_id: r.company_id,
            company_name: r.company_name,
            contract_number: r.contract_number,
            material: r.material,
            sale_price: r.sale_price,
            loaded_net_quantity: r.loaded_net_quantity,
            container_series: r.container_series,
            container_number: r.container_number,
            invoice_number: r.invoice_number,
            final_invoice_amount: res_json["body"]["invoice_details"]["invoice_amount"].to_f,
            advance_amount_recevied: res_json["body"]["invoice_details"]["advance_received"].to_f,
            final_invoice_amount_received: res_json["body"]["invoice_details"]["payment_received"].to_f,
            balance_final_invoice_amount: (res_json["body"]["invoice_details"]["balance_payment"].to_f)
          )
        end
      rescue Exception => e
        puts "----------------------------------------------------------------------------------------"
        puts res
        puts res_json["body"]
        puts "----------------------------------------------------------------------------------------"
      end

    end
  end
end

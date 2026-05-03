class Report::EtaFinalPaymentDetail
  def self.perform
    puts "performing EtaFinalPaymentDetail Email,SMS,Push job."

    EtaReport.destroy_all

    sql = <<-SQL
    SELECT sc.id,
    sc.created as sales_date,
    shippings.date_of_arrival as eta_date,
    shippings.modified as last_updated,
    comp.name AS company_name,
    comp.id AS company_id,
    sc.contract_number,
    preferences.name AS material,
    regions.name AS origin_name,
    ic.container_series,
    ic.loaded_metal_weight AS loaded_net_quantity,
    ic.container_number,
    users_bids.bid_amount + users_bids.margin + transactions.relative_price AS sale_price,
    (select name from ports where id IN (select port_id from transactions where id = sc.transaction_id)) AS destination_port_name,
    vcomp.name AS vendor_name,
    vcon.name AS vendor_country,
    shipping_companies.url AS link_to_update_eta,
    users.token as user_token,
    transactions.id as transaction_id,
    i.id as invoices_id,
    i.invoice_number as invoice_number
    FROM sales_contracts sc
    LEFT JOIN transactions ON transactions.id = sc.transaction_id
    LEFT JOIN users_bids ON users_bids.id = transactions.users_bid_id
    LEFT JOIN users ON users.id = users_bids.user_id
    JOIN companies comp ON comp.id = transactions.company_id
    LEFT JOIN bids ON bids.id = users_bids.bid_id
    LEFT JOIN invoices i ON i.transaction_id = transactions.id
    left JOIN shippings ON i.id = shippings.invoice_id
    left JOIN shipping_companies ON shipping_companies.id = shippings.shipping_company_id
    LEFT JOIN invoice_containers ic on ic.invoice_id = shippings.invoice_id
    LEFT JOIN companies vcomp ON vcomp.id = bids.company_id
    LEFT JOIN countries vcon ON vcon.id = vcomp.country_id
    LEFT JOIN packages ON packages.id = bids.package_id
    LEFT JOIN ports ON packages.port_id = ports.id
    LEFT JOIN regions ON packages.origin_id = regions.id
    LEFT JOIN preferences ON preferences.id = bids.prefference_id
    where
    IFNULL(ic.loaded_metal_weight,0)>0
    and sc.approve != '2'
    and IFNULL(ic.loaded_metal_weight,0)>0
    and IFNULL(ic.container_number,'') !=''
    ORDER BY sc.created DESC;
    SQL

    records_array = SalesContract.find_by_sql(sql)

    records_array.each do |r|
      invoices_id = r.invoices_id
      user_token = r.user_token
      Rails.logger.info "token:#{user_token}"
      url = "#{Figaro.env.api_host}/api_v4/payment/invoice_payment/#{invoices_id}"
      Rails.logger.info url
      res = `curl --max-time 30 --connect-timeout 10 -s -H "token:#{user_token}" #{url}`

      begin
        res_json = JSON.parse(res)
      rescue JSON::ParserError => e
        Rails.logger.error "[EtaFinalPaymentDetail] JSON parse error for invoice #{invoices_id}: #{e.message} — Response: #{res.to_s[0..200]}"
        next
      end

      begin
        if res_json.dig("body", "invoice_details", "balance_payment").to_f > 100
          EtaReport.create(
            sales_date: r.sales_date,
            eta_date: r.eta_date,
            last_updated: r.last_updated,
            company_name: r.company_name,
            company_id: r.company_id,
            contract_number: r.contract_number,
            material: r.material,
            origin_name: r.origin_name,
            container_series: r.container_series,  #Not coming
            loaded_net_quantity: r.loaded_net_quantity,
            container_number: r.container_number,
            sale_price: r.sale_price.to_i,
            destination_port_name: r.destination_port_name,
            vendor_name: r.vendor_name,
            vendor_country: r.vendor_country,
            link_to_update_eta: r.link_to_update_eta, #link to update is not correct, shipping company website link
            invoice_number: r.invoice_number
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

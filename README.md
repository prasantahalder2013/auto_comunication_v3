# Auto Communication to User
Automates scheduled SMS notifications and price data population via Rails background jobs and cron tasks.

<!-- Let them run once or 2,3,4 times a day -->
PopulateAutoPriceData.prepare_data
PopulateAutoPriceDataVendor.prepare_data

<!-- Run This Every hour -->
SendNotificationToCountrySpecificTime.deliver_sms



# Every 6 hour
0 */4 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''PopulateAutoPriceData.prepare_data'\''' > /home/ubuntu/auto_comunication_to_user/log/cron.log 2>&1

0 */4 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''PopulateAutoPriceDataVendor.prepare_data'\''' > /home/ubuntu/auto_comunication_to_user/log/cron.log 2>&1

# Every hour
0 * * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''SendNotificationToCountrySpecificTime.deliver_sms'\''' > /home/ubuntu/auto_comunication_to_user/log/SendNotificationToCountrySpecificTime_cron.log 2>&1


# Every hour(Offer & Requirement Price Available vendor/buyer)
0 * * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''SendNotificationBuyerToCountrySpecificTime.deliver_sms'\''' > /home/ubuntu/auto_comunication_to_user/log/SendNotificationBuyerToCountrySpecificTime_cron.log 2>&1

0 * * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''SendNotificationVendorToCountrySpecificTime.deliver_sms'\''' > /home/ubuntu/auto_comunication_to_user/log/SendNotificationVendorToCountrySpecificTime_cron.log 2>&1


# Every day 3 PM
0 15 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''RunEverydayJob.perform'\''' > /home/ubuntu/auto_comunication_to_user/log/cron.log 2>&1


# Every day 9 AM
0 9 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''OfficeEverydayReportPrepare.new.send_out_sms_report'\''' > /home/ubuntu/auto_comunication_to_user/log/cron.log 2>&1


# Every 15 minutes
*/15 * * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''RunFifteenMinutesJob.perform'\''' > /home/ubuntu/auto_comunication_to_user/log/RunFifteenMinutesJob.log 2>&1
















# Every day 9 AM
0 9 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''OfficeEverydayReportPrepare.new.send_out_sms_report'\''' > /home/ubuntu/auto_comunication_to_user/log/office_report.log 2>&1
0 9 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''MarketingInchargeReport.populate'\''' > /home/ubuntu/auto_comunication_to_user/log/MarketingInchargeReport.log 2>&1


# Every 15 minutes
*/15 * * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''RunFifteenMinutesJob.perform'\''' > /home/ubuntu/auto_comunication_to_user/log/RunFifteenMinutesJob.log 2>&1


# Every 30 minutes
*/30 * * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''SendNotificationToCountrySpecificTime.deliver_sms'\''' > /home/ubuntu/auto_comunication_to_user/log/SendNotificationToCountrySpecificTime_cron.log 2>&1


# Every 6 hour
0 */4 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''PopulateAutoPriceDataVendor.prepare_data'\''' > /home/ubuntu/auto_comunication_to_user/log/every_six_hour.log 2>&1
0 */4 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''PopulateAutoPriceData.prepare_data'\''' > /home/ubuntu/auto_comunication_to_user/log/every_six_hour.log 2>&1


# Every day 1 AM
0 1 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''RunEverydayJob.generate_all_communications'\''' > /home/ubuntu/auto_comunication_to_user/log/everyday_job.log 2>&1


# Every day 2 AM
<!-- 0 2 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''RunEverydayJob.perform'\''' > /home/ubuntu/auto_comunication_to_user/log/everyday_job.log 2>&1
0 2 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''RunEverydayJob.tm_jobs'\''' > /home/ubuntu/auto_comunication_to_user/log/tm_jobs.log 2>&1
0 2 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''RunEverydayJob.webinr_jobs'\''' > /home/ubuntu/auto_comunication_to_user/log/webinr_jobs.log 2>&1
0 2 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''RunEverydayJob.advance_payment_jobs'\''' > /home/ubuntu/auto_comunication_to_user/log/advance_payment_jobs.log 2>&1
0 2 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''RunEverydayJob.prepare_auto_communication_pref'\''' > /home/ubuntu/auto_comunication_to_user/log/everyday_job.log 2>&1 -->


# Every day 2 PM
<!-- 0 14 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''RunEverydayJob.perform'\''' > /home/ubuntu/auto_comunication_to_user/log/everyday_job.log 2>&1
0 14 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''RunEverydayJob.tm_jobs'\''' > /home/ubuntu/auto_comunication_to_user/log/tm_jobs.log 2>&1
0 14 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''RunEverydayJob.webinr_jobs'\''' > /home/ubuntu/auto_comunication_to_user/log/webinr_jobs.log 2>&1
0 14 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''RunEverydayJob.advance_payment_jobs'\''' > /home/ubuntu/auto_comunication_to_user/log/advance_payment_jobs.log 2>&1
0 14 * * * /bin/bash -l -c 'cd /home/ubuntu/auto_comunication_to_user && bundle exec bin/rails runner -e production '\''RunEverydayJob.prepare_auto_communication_pref'\''' > /home/ubuntu/auto_comunication_to_user/log/everyday_job.log 2>&1 -->


class RunFifteenMinutesJob
  def self.perform
    puts "Running RunFifteenMinutesJob at #{Time.now}----------------------------------------------------------------------------------"
    WelcomeEmail.perform
    WelcomeSms.perform
    WelcomeWhatsapp.perform
    puts "Finishing RunFifteenMinutesJob -----------------------------------------------------------------------------------------------------------"
    puts "DateTime: #{Time.now}"
    puts "---------------------------------------------------------------------------------------------------------------------------------"
  end
end

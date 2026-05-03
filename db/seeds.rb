# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: 'Star Wars' }, { name: 'Lord of the Rings' }])
#   Character.create(name: 'Luke', movie: movies.first)


# app = Rpush::Apns::App.new
# app.name = "ios_app_buyer"
# app.certificate = File.read(Rails.root.join('public','cert','apns-buyer-pro.pem').to_s)
# app.environment = "production" # APNs environment.
# app.password = nil
# app.connections = 1
# app.save!

# app = Rpush::Apns::App.new
# app.name = "ios_app_vendor"
# app.certificate = File.read(Rails.root.join('public','cert','apns-vendor-pro.pem').to_s)
# app.environment = "production" # APNs environment.
# app.password = nil
# app.connections = 1
# app.save!

app = Rpush::Apns2::App.new
app.name = "ios_app_buyer_staging"
app.certificate = File.read(Rails.root.join('public','cert','apns-buyer-dev.pem').to_s)
app.environment = "development"
app.password = "admin"
app.bundle_id = "com.metalmann.buyer" # the unique bundle id of the app, like com.example.appname
app.connections = 1
app.save!

app = Rpush::Apns2::App.new
app.name = "ios_app_vendor_staging"
app.certificate = File.read(Rails.root.join('public','cert','apns-vendor-dev.pem').to_s)
app.environment = "development"
app.password = "admin"
app.bundle_id = "com.metalmann.vendor" # the unique bundle id of the app, like com.example.appname
app.connections = 1
app.save!

app = Rpush::Apns2::App.new
app.name = "ios_app_buyer"
app.certificate = File.read(Rails.root.join('public','cert','apns-buyer-pro.pem').to_s)
app.environment = "production"
app.password = "abcd1234"
app.bundle_id = "com.metalmann.buyer" # the unique bundle id of the app, like com.example.appname
app.connections = 1
app.save!

app = Rpush::Apns2::App.new
app.name = "ios_app_vendor"
app.certificate = File.read(Rails.root.join('public','cert','apns-vendor-pro.pem').to_s)
app.environment = "production"
app.password = "abcd1234"
app.bundle_id = "com.metalmann.vendor" # the unique bundle id of the app, like com.example.appname
app.connections = 1
app.save!

app = Rpush::Gcm::App.new
app.name = "android_app_buyer"
app.auth_key = "AAAAA9Wgvh8:APA91bHPD2ibLWqzKLxFYnoCTrAy9aqjbPv4nAoXJyctG-jXi8MORoGHZacvQ0Rh3R1T8z4xRA6GsKwMw2IWaisf0UxeNF8K3mqfM5nEvFUk3GLvimXGakeB58Y_CD2kpd5T_zQvpEiX"
app.connections = 1
app.save!

app = Rpush::Gcm::App.new
app.name = "android_app_vendor"
app.auth_key = "AAAAA9Wgvh8:APA91bHPD2ibLWqzKLxFYnoCTrAy9aqjbPv4nAoXJyctG-jXi8MORoGHZacvQ0Rh3R1T8z4xRA6GsKwMw2IWaisf0UxeNF8K3mqfM5nEvFUk3GLvimXGakeB58Y_CD2kpd5T_zQvpEiX"
app.connections = 1
app.save!
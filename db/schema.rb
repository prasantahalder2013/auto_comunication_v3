# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 2022_08_13_105331) do

  create_table "admin_authorized_departments", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "metalman_department_id", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["metalman_department_id"], name: "metalman_department_id"
    t.index ["user_id"], name: "user_id"
  end

  create_table "admin_authorized_user_access_roles", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "user_id", limit: 55
    t.integer "role_id", default: 0
    t.binary "read_only", limit: 1
    t.binary "readwrite", limit: 1
    t.datetime "created"
    t.datetime "modified"
  end

  create_table "admin_authorized_user_access_roles_backup", id: false, charset: "latin1", force: :cascade do |t|
    t.integer "id", default: 0, null: false
    t.string "user_id", limit: 55
    t.integer "role_id", default: 0
    t.binary "read_only", limit: 1
    t.binary "readwrite", limit: 1
    t.datetime "created"
    t.datetime "modified"
  end

  create_table "admin_ip", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 200, null: false
    t.string "device_type", limit: 200, null: false
    t.string "ip_address", limit: 200, default: "", null: false
    t.column "ip_access", "enum('yes','no')", default: "yes", null: false
    t.index ["id"], name: "id"
  end

  create_table "advance_payment_pendings", charset: "latin1", force: :cascade do |t|
    t.datetime "sales_date"
    t.string "sales_price"
    t.integer "number_of_days_since_sales_was_confirmed"
    t.string "company_name"
    t.string "customer_name"
    t.string "sales_contract_number"
    t.string "material"
    t.string "origin"
    t.string "contract_quantity"
    t.string "advance_to_pay"
    t.string "advance_received"
    t.string "balance_advance_amount"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "app_build_versions", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "buyer_android_version", limit: 45
    t.boolean "buyer_Android_mandatory", default: false
    t.string "buyer_iOs_version", limit: 45
    t.boolean "buyer_iOS_mandatory", default: false
    t.string "vendor_android_version", limit: 45
    t.boolean "vendor_Android_mandatory", default: false
    t.string "vendor_iOs_version", limit: 45
    t.boolean "vendor_iOS_mandatory", default: false
    t.datetime "created"
    t.boolean "isactive", default: true
  end

  create_table "associate_orgs", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 55, null: false
    t.integer "country_id", null: false
    t.integer "requested_by", comment: "company_id"
    t.column "approve", "enum('0','1','2')", default: "0", null: false
    t.datetime "created", null: false
    t.datetime "modified"
    t.index ["country_id"], name: "country_id"
    t.index ["name", "country_id"], name: "name", unique: true
    t.index ["requested_by"], name: "requested_by"
  end

  create_table "associate_orgs_temp", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "name", limit: 55, null: false
    t.column "deleted", "enum('0','1')", default: "0", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["user_id"], name: "user_id"
  end

  create_table "attachments", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "email_id", null: false
    t.string "file_name", limit: 45, null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["email_id"], name: "email_id"
    t.index ["email_id"], name: "fk_email_id_idx"
  end

  create_table "auto_communication_contents", charset: "utf8", force: :cascade do |t|
    t.string "communication_identifier"
    t.string "communication_type"
    t.string "user_type"
    t.text "content"
    t.text "subject"
    t.text "communication_info"
    t.text "communication_detail"
    t.text "required_user_action"
    t.text "frequency"
    t.text "stop_condition"
    t.text "restart_condition"
    t.boolean "bidder", default: false
    t.boolean "team", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "dynamic", default: false
    t.integer "notification_time"
    t.boolean "send_with_other", default: false
    t.string "template_id", limit: 45
    t.string "header", limit: 45
    t.string "group_name"
  end

  create_table "auto_communication_errors", charset: "latin1", force: :cascade do |t|
    t.text "exception_details", size: :long
    t.string "module"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "auto_communication_preferences", charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.boolean "active", default: true
    t.string "communication_identifier"
    t.string "communication_type"
    t.string "user_type"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "auto_generate_doc_master", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "doc_name", limit: 100, null: false
    t.text "doc_format", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "bank_statements", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "payment_id", null: false
    t.string "file_name", limit: 45, null: false
    t.string "file_path", limit: 100
    t.column "is_approved", "enum('pending','approved','rejected')", default: "pending", null: false
    t.string "comments", limit: 500
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["payment_id"], name: "payment_id"
    t.index ["payment_id"], name: "payment_id_2"
  end

  create_table "bid_auto_revisions", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "bid_id", null: false
    t.string "revision_value", limit: 100, null: false
    t.column "revision_value_in", "enum('percent','USD')", null: false
    t.column "revision_type", "enum('positive','negative')", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["bid_id"], name: "bid_id"
  end

  create_table "bid_buyer_relation", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "bid_id", null: false
    t.integer "buyer_company_id", null: false
    t.integer "bidder_id"
    t.index ["bid_id", "buyer_company_id"], name: "bid_company_id", unique: true
    t.index ["bid_id"], name: "bid_id"
    t.index ["bidder_id"], name: "bidder_id"
    t.index ["buyer_company_id"], name: "buyer_company_id"
  end

  create_table "bid_buyer_relations", charset: "latin1", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "bid_discounts", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "bid_id", null: false
    t.string "other_metal_content_percent", limit: 30, null: false
    t.string "margin_percent", limit: 30, null: false
    t.integer "USD_discount", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["bid_id"], name: "bid_id"
  end

  create_table "bid_flags", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "bid_id", null: false
    t.text "status", null: false
    t.index ["bid_id"], name: "bid_id"
  end

  create_table "bid_port_prices", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "bid_id", null: false
    t.integer "port_id", null: false
    t.float "port_range_start", limit: 53
    t.float "port_range_end", limit: 53
    t.float "port_fix_value", limit: 53
    t.float "port_min_value", limit: 53
    t.column "value_in", "enum('percent','USD')", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["bid_id"], name: "bid_id"
    t.index ["port_id"], name: "port_id"
  end

  create_table "bids", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "package_id", null: false
    t.integer "prefference_id", null: false
    t.column "type", "enum('fixed_price','fixed_lme','range_price','range_lme','open_price','open_lme')", null: false
    t.integer "company_id", comment: "company_id =1 incase of metalmann"
    t.integer "currency_id", null: false
    t.string "currency_fluctuation", limit: 100, comment: "Currency Fluctuation %"
    t.string "current_currency_value", limit: 100
    t.string "LME_fluctuation", limit: 100, comment: "LME Fluctuation %"
    t.column "LME_fluctuation_type", "enum('Percent','USD')"
    t.string "current_LME_rate", limit: 100
    t.string "initial_LME_rate"
    t.string "fix_price_amount", limit: 30
    t.string "minimum_val", limit: 150
    t.string "range_start", limit: 20
    t.string "range_end", limit: 20
    t.integer "advance_payment_percent"
    t.datetime "bid_start_on", null: false
    t.datetime "bid_end_on", null: false
    t.integer "fixation_period"
    t.string "fixation_text", limit: 100
    t.text "LME_type"
    t.text "discount_condition"
    t.string "option", limit: 100
    t.text "additional_info"
    t.text "modified_additional_info"
    t.integer "auto_withdrawal"
    t.text "offer_revision", size: :long
    t.integer "revision_count", default: 0, null: false
    t.integer "is_sold", null: false
    t.column "approval_status", "enum('yes','no')", default: "no"
    t.boolean "suspend", default: false, null: false
    t.column "draft", "enum('0','1')", default: "0", null: false
    t.integer "notification_time_interval", null: false
    t.timestamp "last_notification_sent", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.integer "deleted", limit: 1, default: 0
    t.index ["company_id"], name: "company_id"
    t.index ["company_id"], name: "company_id_2"
    t.index ["currency_id"], name: "currency_id"
    t.index ["package_id"], name: "backage_id_idx"
    t.index ["package_id"], name: "package_id"
    t.index ["package_id"], name: "package_id_2"
    t.index ["prefference_id"], name: "prefference_id"
  end

  create_table "bids_draft", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.text "data", size: :long, null: false
    t.index ["company_id"], name: "company_id"
  end

  create_table "bids_draft_images", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "draft_id", null: false
    t.column "image_type", "enum('product_images','composition_images','previous_loading_images','desc_pdf')", null: false
    t.string "media_type", null: false
    t.string "image_name", null: false
    t.index ["draft_id"], name: "bids_draft_images_ibfk_1"
  end

  create_table "bills_and_agreements", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "invoice_id", null: false
    t.string "file_name", limit: 45, null: false
    t.column "category", "enum('bill','agreement','acknowledge')", null: false
    t.column "mm_status", "enum('uploaded','requested','approved')", default: "uploaded", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["invoice_id"], name: "invoice_id_idx"
  end

  create_table "bl_instruction_buyer", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "preference_id", null: false
    t.integer "bl_instruction_id", null: false
    t.index ["bl_instruction_id"], name: "bl_instruction_id"
    t.index ["company_id", "preference_id"], name: "bl_instruction_buyer_index", unique: true
    t.index ["preference_id"], name: "preference_id"
  end

  create_table "bl_instructions_buyer_master", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "key", limit: 25, null: false
    t.string "description", null: false
    t.column "default", "enum('yes','no')", default: "no", null: false
    t.binary "isactive", limit: 1
  end

  create_table "broadcast_communications", charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.string "communication_type"
    t.string "subject"
    t.text "description"
    t.boolean "communication_attachment", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "attachments"
  end

  create_table "business_organizations", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 45, null: false
    t.string "bank_name", limit: 75, null: false
    t.string "account_number", limit: 200, null: false
    t.string "branch", limit: 100, null: false
    t.string "bank_address", limit: 500
    t.string "rtgs", limit: 45, null: false
    t.string "iban", limit: 50
    t.string "swift", limit: 50
    t.string "pan", limit: 50
    t.string "gst", limit: 50
    t.string "company_address", limit: 500
    t.string "logo_name", limit: 45, null: false
    t.text "other_fields", null: false
    t.integer "country"
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.string "contact_name", limit: 50
    t.string "contact_phone", limit: 50
    t.string "contact_email", limit: 50
    t.index ["country"], name: "country"
  end

  create_table "business_ready_buyer_company_report", charset: "latin1", force: :cascade do |t|
    t.integer "company_id"
    t.string "name"
    t.string "city"
    t.string "country"
    t.string "bidder_name"
    t.boolean "kyc_approved", default: false
    t.boolean "bank_approved", default: false
  end

  create_table "business_ready_vendor_company_report", charset: "latin1", force: :cascade do |t|
    t.integer "company_id"
    t.string "name"
    t.string "city"
    t.string "country"
    t.string "bidder_name"
    t.boolean "kyc_approved", default: false
    t.boolean "bank_approved", default: false
  end

  create_table "business_ready_vendor_company_reports", charset: "latin1", force: :cascade do |t|
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "business_types", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 45, null: false
    t.datetime "created"
    t.datetime "modified"
  end

  create_table "buyer_buying_company_data", charset: "latin1", force: :cascade do |t|
    t.string "buyer"
    t.string "name_of_company"
    t.text "billing_address"
    t.text "office_address"
    t.string "city"
    t.string "country"
    t.string "zip_code"
    t.string "rating"
    t.text "description"
    t.string "additional_info"
    t.string "exposure_limit"
    t.string "default_requirement_apprval"
    t.string "total_no_of_users"
    t.text "ports"
    t.boolean "201_grade"
    t.boolean "202_grade"
    t.boolean "205_grade"
    t.boolean "2204_grade"
    t.boolean "2507_grade"
    t.boolean "304_grade"
    t.boolean "316_grade"
    t.boolean "409_grade"
    t.boolean "410_grade"
    t.boolean "430_grade"
    t.boolean "6061_extrusion"
    t.boolean "al__primary_and_alloy"
    t.boolean "alloy_a356_ingots"
    t.boolean "alloy_adc_12_ingots"
    t.boolean "aluminium"
    t.boolean "aroma"
    t.boolean "barley"
    t.boolean "berry"
    t.boolean "birch"
    t.boolean "birch_cliff"
    t.boolean "brass__bronze"
    t.boolean "burly"
    t.boolean "candy"
    t.boolean "cliff"
    t.boolean "clove"
    t.boolean "cobra"
    t.boolean "cocoa"
    t.boolean "copper"
    t.boolean "dandy"
    t.boolean "darth"
    t.boolean "daunt"
    t.boolean "decoy"
    t.boolean "delta"
    t.boolean "depth"
    t.boolean "dream"
    t.boolean "drink"
    t.boolean "droid"
    t.boolean "drove"
    t.boolean "druid"
    t.boolean "ebony"
    t.boolean "ebulent"
    t.boolean "ecstatic"
    t.boolean "eland"
    t.boolean "elder"
    t.boolean "elias"
    t.boolean "elmo"
    t.boolean "enerv"
    t.boolean "engel"
    t.boolean "erin"
    t.boolean "fence"
    t.boolean "ferry"
    t.boolean "grape"
    t.boolean "hitch"
    t.boolean "honey"
    t.boolean "house"
    t.boolean "ideal"
    t.boolean "indian"
    t.boolean "ivory"
    t.boolean "junto"
    t.boolean "label"
    t.boolean "lark"
    t.boolean "lead"
    t.boolean "lemon"
    t.boolean "lemur"
    t.boolean "magnesium"
    t.boolean "maize"
    t.boolean "major"
    t.boolean "malar"
    t.boolean "malic"
    t.boolean "melon"
    t.boolean "mill_berry"
    t.boolean "mixed_al_scrap"
    t.boolean "mixed_metals"
    t.boolean "naggy"
    t.boolean "nascent"
    t.boolean "niche"
    t.boolean "nickel"
    t.boolean "nickel_silver"
    t.boolean "niece"
    t.boolean "night"
    t.boolean "noble"
    t.boolean "nomad"
    t.boolean "ocean"
    t.boolean "other_grades_specify"
    t.boolean "pales"
    t.boolean "pallu"
    t.boolean "palms"
    t.boolean "parch"
    t.boolean "pekoe"
    t.boolean "primary_billets"
    t.boolean "primary_ingots"
    t.boolean "racks"
    t.boolean "radio"
    t.boolean "rains"
    t.boolean "rakes"
    t.boolean "ranch"
    t.boolean "ranks"
    t.boolean "raves"
    t.boolean "relay"
    t.boolean "rents"
    t.boolean "rink"
    t.boolean "rono"
    t.boolean "roper"
    t.boolean "ropes"
    t.boolean "roses"
    t.boolean "sabot"
    t.boolean "saves"
    t.boolean "saw_ingots"
    t.boolean "scabs"
    t.boolean "scoot"
    t.boolean "scope"
    t.boolean "score"
    t.boolean "screen"
    t.boolean "scribe"
    t.boolean "scroll"
    t.boolean "scrub"
    t.boolean "scull"
    t.boolean "seal"
    t.boolean "seam"
    t.boolean "sheema"
    t.boolean "shelf"
    t.boolean "shelmo"
    t.boolean "si_553"
    t.boolean "silicon"
    t.boolean "small_elmo"
    t.boolean "stainless_steel"
    t.boolean "tablet"
    t.boolean "tabloid"
    t.boolean "taboo"
    t.boolean "taint_tabor"
    t.boolean "take"
    t.boolean "talc"
    t.boolean "talcred"
    t.boolean "taldack"
    t.boolean "taldon"
    t.boolean "taldork"
    t.boolean "tale"
    t.boolean "talk_clean"
    t.boolean "talk_fe"
    t.boolean "tall"
    t.boolean "tally_clean"
    t.boolean "tally_irony"
    t.boolean "talon"
    t.boolean "tann"
    t.boolean "tarry_a"
    t.boolean "tarry_b"
    t.boolean "tarry_c"
    t.boolean "tassel"
    t.boolean "taste"
    t.boolean "tata__mil_finish"
    t.boolean "teens"
    t.boolean "telic"
    t.boolean "tense"
    t.boolean "tense__shredded"
    t.boolean "tepid"
    t.boolean "terse"
    t.boolean "tesla"
    t.boolean "tetra"
    t.boolean "thigh"
    t.boolean "thirl"
    t.boolean "thorn"
    t.boolean "throb"
    t.boolean "tin"
    t.boolean "tooth"
    t.boolean "toto"
    t.boolean "toughtaboo"
    t.boolean "tread"
    t.boolean "tread_irony"
    t.boolean "trill__acsr"
    t.boolean "troma"
    t.boolean "trump"
    t.boolean "tt__cut_sheared"
    t.boolean "tt__shredded"
    t.boolean "tt__utensils"
    t.boolean "tutu"
    t.boolean "twang"
    t.boolean "tweak"
    t.boolean "twire"
    t.boolean "twirl"
    t.boolean "twist"
    t.boolean "twitch"
    t.boolean "ultra"
    t.boolean "vader"
    t.boolean "vaunt"
    t.boolean "wafer"
    t.boolean "walnut"
    t.boolean "wine"
    t.boolean "wood"
    t.boolean "world"
    t.boolean "zebra"
    t.boolean "zeppelin"
    t.boolean "zeyda"
    t.boolean "zinc"
    t.boolean "zorba"
    t.boolean "zurik"
  end

  create_table "buyer_company_data", charset: "latin1", force: :cascade do |t|
    t.string "company"
    t.string "city"
    t.string "country"
    t.string "rating"
    t.string "total_number_registered_users"
    t.string "bidder_name"
    t.string "bidder_status"
    t.string "bidder_mobile"
    t.string "bidder_email"
    t.string "bidder_rating"
    t.string "bidder_passcode"
    t.string "bidder_first_registered_on"
    t.string "bidder_last_viewed_on"
    t.json "team_members"
    t.text "team_members_text"
    t.text "ports"
    t.json "preferences"
  end

  create_table "buyer_doc_files", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "invoice_id"
    t.integer "doc_type", null: false
    t.column "upload_type", "enum('copy','original')", null: false
    t.string "file_name", limit: 100
    t.string "file_path", limit: 500
    t.column "is_approved", "enum('pending','reported','verified')", default: "pending", null: false
    t.string "comments", limit: 500
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "buyer_doc_master", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "doc_name", limit: 100, null: false
    t.string "original_doc_name", limit: 100
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.column "type", "enum('fob','cif','both')", default: "both"
    t.integer "sort_order", default: 100
    t.string "column_identifier", limit: 50
    t.string "org_column_identifier", limit: 50
    t.binary "isActive", limit: 1, default: "b'1'"
  end

  create_table "buyer_doc_master_countrywise", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "doc_type_id", null: false
    t.integer "country_id", null: false
    t.string "local_doc_name", limit: 100
    t.string "local_original_doc_name", limit: 100
    t.column "required", "enum('0','1')", default: "1", null: false
    t.binary "isActive", limit: 1, default: "b'1'"
  end

  create_table "buyer_notifications_settings", charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.boolean "not_viewing_offers_email", default: true
    t.boolean "not_viewing_offers_sms", default: true
    t.boolean "not_viewing_offers_push", default: true
    t.boolean "how_to_use_chat_email", default: true
    t.boolean "how_to_use_chat_push", default: true
    t.boolean "how_to_use_info_section_email", default: true
    t.boolean "how_to_use_info_section_push", default: true
    t.boolean "invitation_to_download_app_email", default: true
    t.boolean "invitation_to_download_app_sms", default: true
    t.boolean "daily_price_notification_sms", default: true
    t.boolean "to_agree_to_tc_flow_email", default: true
    t.boolean "to_agree_to_tc_flow_sms", default: true
    t.boolean "to_click_on_login_start_email", default: true
    t.boolean "to_click_on_login_start_sms", default: true
    t.boolean "to_complete_registration_email", default: true
    t.boolean "to_complete_registration_sms", default: true
    t.boolean "to_fill_kyc_and_bank_detail_email", default: true
    t.boolean "to_fill_kyc_and_bank_detail_sms", default: true
    t.boolean "update_app_notification_sms", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "to_fill_kyc_and_bank_detail_push", default: true
    t.boolean "reminder_invitation_to_download_app_sms", default: true
    t.boolean "reminder_invitation_to_download_app_email", default: true
  end

  create_table "buyer_offer_activities", charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "offer_id"
    t.string "offer_type"
    t.boolean "viewed_offer", default: false
    t.datetime "viewed_offer_on"
    t.boolean "brought_offer", default: false
    t.datetime "brought_offer_on"
    t.boolean "placed_bid_to_offer", default: false
    t.datetime "placed_bid_to_offer_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "buyer_ports", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "user_id"
    t.integer "port_id", null: false
    t.timestamp "created", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.index ["company_id"], name: "company_id"
    t.index ["port_id"], name: "port_id"
    t.index ["user_id"], name: "user_id"
  end

  create_table "buyer_ports_facilitator_actual", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "user_id"
    t.integer "port_id", null: false
    t.timestamp "created", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.index ["company_id"], name: "company_id"
    t.index ["port_id"], name: "port_id"
    t.index ["user_id"], name: "user_id"
  end

  create_table "buyer_requirement_activities", charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "requirement_id"
    t.string "requirement_type"
    t.boolean "requirement_posted", default: true
    t.datetime "requirement_posted_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "chat_channels", charset: "latin1", force: :cascade do |t|
    t.string "slug"
    t.json "participants"
    t.integer "vendor_id"
    t.integer "buyer_id"
    t.string "chat_type"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "chat_display_name"
    t.json "participants_display_names"
    t.json "unread_message_count"
    t.string "chat_entity_type"
    t.integer "chat_entity_type_id"
    t.string "user_display_name_to_vendor"
    t.string "user_display_name_to_buyer"
    t.boolean "channel_freeze"
    t.boolean "archived", default: false
  end

  create_table "chat_messages", charset: "latin1", force: :cascade do |t|
    t.text "message"
    t.integer "sender_id"
    t.integer "receiver_id"
    t.string "sender_name"
    t.string "receiver_name"
    t.boolean "seen"
    t.datetime "seen_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "chat_channel_id"
    t.text "original_message"
    t.boolean "mmi_approved", default: false
    t.boolean "mmi_reply"
    t.integer "hide_message_from"
    t.integer "parent_id"
  end

  create_table "chat_push_notifications", charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "total_unread_count"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "sent"
  end

  create_table "ci_sessions", id: { type: :string, limit: 40 }, charset: "latin1", force: :cascade do |t|
    t.string "ip_address", limit: 45, null: false
    t.integer "timestamp", default: 0, null: false, unsigned: true
    t.binary "data", null: false
    t.index ["timestamp"], name: "ci_sessions_timestamp"
  end

  create_table "communication_send_condition_and_counts", charset: "latin1", force: :cascade do |t|
    t.string "communication_identifier"
    t.string "communication_type"
    t.string "user_type"
    t.integer "user_id"
    t.integer "message_sent_count", default: 0
    t.boolean "limit_reached", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "companies", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 75, null: false
    t.binary "is_mmi_company", limit: 1, default: "b'0'"
    t.datetime "created"
    t.datetime "modified"
    t.column "bussiness_type", "enum('import','export','both')", null: false
    t.column "raiting", "enum('positive','negative','unknown')", default: "unknown", null: false
    t.text "office_address", null: false
    t.string "company_phone", limit: 30
    t.text "billing_address"
    t.integer "country_id", null: false
    t.string "city", limit: 150
    t.string "zipcode", limit: 50, null: false
    t.string "website"
    t.string "company_logo", limit: 50
    t.text "description"
    t.text "additional_info"
    t.string "associate_org_id"
    t.integer "risk_point", default: 10, null: false
    t.column "company_status", "enum('approve','requested')", default: "approve", null: false
    t.column "default_bidding_approval", "enum('yes','no')", default: "no", null: false
    t.string "buyer_pan", limit: 100
    t.string "marketing_incharge"
    t.string "marketing_incharge_number"
    t.string "marketing_incharge_email"
    t.text "notes"
    t.string "courier_address1", limit: 100
    t.string "courier_address2", limit: 100
    t.string "courier_address3", limit: 100
    t.string "courier_city", limit: 100
    t.string "courier_country", limit: 100
    t.string "courier_zip", limit: 15
    t.text "business_history"
    t.float "annual_turnover", limit: 53
    t.float "manufacturing_capacity", limit: 53
    t.index ["associate_org_id"], name: "associate_org_id"
    t.index ["country_id"], name: "country_id"
    t.index ["name", "country_id", "zipcode"], name: "name", unique: true
  end

  create_table "company_assets", id: :integer, charset: "utf8", collation: "utf8_unicode_ci", force: :cascade do |t|
    t.integer "company_id"
    t.string "file_name", null: false
    t.datetime "uploaded_on", null: false
    t.column "status", "enum('1','0')", default: "1", null: false, comment: "1=Active, 0=Inactive"
    t.string "asset_type"
  end

  create_table "company_associate_organizations", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "associate_org_id", null: false
    t.index ["associate_org_id"], name: "associate_org_id"
    t.index ["company_id", "associate_org_id"], name: "company_associate_org_composit", unique: true
    t.index ["company_id"], name: "company_id"
  end

  create_table "company_business_organizations_tag", id: :integer, charset: "utf8", collation: "utf8_unicode_ci", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "business_organization_id", null: false
    t.index ["business_organization_id"], name: "business_organization_id"
    t.index ["company_id"], name: "company_id"
  end

  create_table "company_diligence_records", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.string "serial_number", limit: 150
    t.string "nature_of_document", limit: 250
    t.column "type_of_record", "enum('financial','kyc','misc')"
    t.string "document_assets"
    t.datetime "created_at", default: -> { "CURRENT_TIMESTAMP" }
    t.datetime "updated_at", default: -> { "CURRENT_TIMESTAMP" }
  end

  create_table "company_notes", id: :integer, charset: "utf8", force: :cascade do |t|
    t.integer "company_id"
    t.string "date", limit: 50
    t.text "note"
    t.column "note_type", "enum('NOTE','INTRO_WEBINAR','FEATURE_WEBINAR','TXN_WEBINAR')", default: "NOTE"
  end

  create_table "company_product_import_history", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "product_name", null: false
    t.json "date_quantity", null: false
    t.integer "category_id"
    t.integer "company_id", null: false
    t.timestamp "created_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.timestamp "updated_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
  end

  create_table "company_referral_options", id: :integer, default: nil, charset: "utf8", force: :cascade do |t|
    t.integer "introducer_allowed"
    t.integer "facilitator_allowed"
    t.string "reward_insentives", limit: 45
    t.string "business_insentives", limit: 45
    t.string "isModified", limit: 45
  end

  create_table "company_upcoming_appointments", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id"
    t.string "date", limit: 50
    t.text "appointment_note"
  end

  create_table "components", id: :integer, charset: "latin1", force: :cascade do |t|
    t.column "title", "enum('text_file','text_date_file')", null: false
    t.text "description", null: false
  end

  create_table "composion_media", id: :integer, charset: "latin1", force: :cascade do |t|
    t.column "media_type", "enum('image','video')", default: "image", null: false
    t.string "file_name", null: false
    t.integer "offer_id", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["offer_id"], name: "offer_id"
    t.index ["offer_id"], name: "offer_id_2"
    t.index ["offer_id"], name: "offer_id_3"
  end

  create_table "computed_analytics_dates", charset: "latin1", force: :cascade do |t|
    t.json "vendor_data"
    t.json "buyer_data"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "buyer_offer_data"
    t.json "buyer_rate_sms_tracker_data"
    t.json "vendor_rate_sms_tracker_data"
  end

  create_table "contact_us", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 100, null: false
    t.string "company_name", limit: 100, null: false
    t.string "contact_number", limit: 100
    t.string "email", limit: 150, null: false
    t.text "message", null: false
    t.datetime "add_date"
  end

  create_table "container_sizes", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "size", limit: 50, null: false
  end

  create_table "copy_documents", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "invoice_id", null: false
    t.column "seas_sales_aggrement_status", "enum('pending','reported','verified')", default: "pending", null: false
    t.column "seas_invoices_status", "enum('pending','reported','verified')", default: "pending", null: false
    t.column "customer_letter_status", "enum('pending','reported','verified')", default: "pending", null: false
    t.column "shipping_line_letter_status", "enum('pending','reported','verified')", default: "pending", null: false
    t.column "draft_bill_loading_status", "enum('pending','reported','verified')", default: "pending", null: false
    t.column "psic_status", "enum('pending','reported','verified')", default: "pending", null: false
    t.column "insurance_copy_status", "enum('pending','reported','verified')", default: "pending", null: false
    t.column "annex_status", "enum('pending','reported','verified')", default: "pending", null: false
    t.column "other1_status", "enum('pending','reported','verified')", default: "pending", null: false
    t.column "other2_status", "enum('pending','reported','verified')", default: "pending", null: false
    t.integer "notification_status", default: 0, null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["invoice_id"], name: "invoice_id_idx"
  end

  create_table "copy_documents_extra_files", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "copy_document_id", null: false
    t.column "file_category", "enum('original_aggrement','original_invoice','original_customer_letter','original_shipping_letter','original_bill_loading','original_psic','original_insurance','commercial_invoice','packing_list','origin_certificate','form9','pollution_certificate','iec_certificate','import_sales','cert_analysis','annex','other1','other2')", null: false
    t.string "file_name", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["copy_document_id"], name: "copy_document_id"
  end

  create_table "copy_documents_files", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "copy_document_id", null: false
    t.string "file_name", null: false
    t.column "file_category", "enum('aggrement','invoice','customer_letter','shipping_letter','bill_loading','psic','insurance')", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["copy_document_id"], name: "copy_document_id_idx"
  end

  create_table "countries", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 55
    t.string "code", limit: 15
    t.column "bussiness_type", "enum('import','export','both')", null: false
    t.string "country_code", limit: 50, default: "00", null: false
    t.integer "phone_length"
    t.binary "phone_start_with_zero", limit: 1
    t.string "currency_name", limit: 100, null: false
    t.string "currency_code", limit: 100, null: false
    t.datetime "created"
    t.datetime "modified"
    t.column "rating", "enum('positive','negative')", default: "positive"
  end

  create_table "country_components", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "component_id", null: false
    t.integer "country_id", null: false
    t.index ["component_id"], name: "component_id"
    t.index ["country_id"], name: "country_id"
  end

  create_table "country_referral_options", id: :integer, default: nil, charset: "utf8", force: :cascade do |t|
    t.binary "introducer_allowed", limit: 1
    t.binary "facilitator_allowed", limit: 1
    t.string "reward_insentives", limit: 45
    t.string "business_insentives", limit: 45
  end

  create_table "countryport", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "country", null: false
    t.integer "port", null: false
    t.index ["country"], name: "country"
    t.index ["port"], name: "port"
  end

  create_table "courier_companies", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 45
    t.string "website", limit: 45
    t.string "trackingurl", limit: 45
    t.datetime "created"
    t.datetime "modified"
    t.binary "isactive", limit: 1
    t.string "test", limit: 45
  end

  create_table "courier_details_pending_details_reports", charset: "latin1", force: :cascade do |t|
    t.string "sales_date"
    t.integer "number_of_days_since_original_bl_uploaded"
    t.string "company_name"
    t.string "contract_number"
    t.string "invoice_number"
    t.string "material"
    t.string "origin_name"
    t.string "container_series"
    t.string "loaded_net_quantity"
    t.string "container_number"
    t.string "eta"
    t.string "sale_price"
    t.string "destination_port_name"
    t.string "vendor_name"
    t.string "vendor_country"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "currencies", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 45, null: false
    t.string "currency_code", limit: 5, null: false
    t.string "currency_fluctuation", limit: 100, null: false
  end

  create_table "currencies_exchange_rates", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 45, null: false
    t.string "currency_code", limit: 5, default: "", null: false
    t.string "exchange_rate"
    t.string "etag", limit: 100, null: false
    t.datetime "created"
    t.datetime "modified"
  end

  create_table "dashboardCount", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 45
    t.integer "count"
    t.datetime "modified"
  end

  create_table "data_migrateds", charset: "latin1", force: :cascade do |t|
    t.string "class_type"
    t.integer "class_identifier"
    t.integer "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "default_margin", charset: "latin1", force: :cascade do |t|
    t.integer "margin_dollar", null: false
    t.integer "margin_percentage", null: false
    t.decimal "discount", precision: 5, scale: 2, null: false
  end

  create_table "desc_pdf", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "file_name", null: false
    t.integer "offer_id", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["offer_id"], name: "offer_id"
  end

  create_table "device_change_request", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "new_device_id", limit: 50, null: false
    t.text "token", null: false
    t.column "os", "enum('ios','android')", null: false
    t.index ["user_id"], name: "user_id"
  end

  create_table "devices", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id", null: false
    t.text "device_token"
    t.column "os", "enum('android','ios')"
    t.string "app_version_installed", limit: 45
    t.datetime "created"
    t.datetime "modified"
    t.index ["user_id"], name: "user_id_idx"
  end

  create_table "do_you_know_series", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.string "file"
    t.datetime "created_at", null: false
    t.datetime "updated_at"
    t.boolean "login_required", default: false
    t.integer "position"
    t.string "user_type", limit: 45, default: "buyer"
  end

  create_table "document_receipts", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "invoice_id", null: false
    t.string "courier_number", limit: 100, null: false
    t.integer "courier_service_id"
    t.string "courier_service_name", limit: 100, null: false
    t.string "courier_website", limit: 150, null: false
    t.datetime "estimated_date", null: false
    t.integer "is_confirmed", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["invoice_id"], name: "invoice_id_idx"
  end

  create_table "documents_email_sent_history", id: :integer, charset: "latin1", force: :cascade do |t|
    t.column "doc_type", "enum('copy_doc','org_doc')"
    t.integer "doc_id"
    t.datetime "date_sent"
  end

  create_table "emails", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "metalman_department_id"
    t.integer "sender_id"
    t.integer "receiver_id"
    t.integer "parent_id"
    t.string "subject", default: "No Subject", null: false
    t.text "message", null: false
    t.boolean "is_read", default: false, null: false
    t.datetime "created"
    t.datetime "modified"
    t.boolean "is_read_by_admin", default: false
    t.index ["metalman_department_id"], name: "email_category_id_idx"
    t.index ["receiver_id"], name: "receiver_id"
    t.index ["sender_id"], name: "sender_id"
  end

  create_table "eta_reports", charset: "latin1", force: :cascade do |t|
    t.string "sales_date"
    t.string "eta_date"
    t.string "last_updated"
    t.string "company_name"
    t.string "contract_number"
    t.string "material"
    t.string "origin_name"
    t.string "container_series"
    t.string "loaded_net_quantity"
    t.string "container_number"
    t.string "sale_price"
    t.string "destination_port_name"
    t.string "vendor_name"
    t.string "vendor_country"
    t.string "link_to_update_eta"
  end

  create_table "facilitation_subcategoriwise_countrywise", primary_key: "sequence", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "pref_id"
    t.integer "origin_id"
    t.integer "facilitation_amount"
    t.datetime "date_of_updation"
  end

  create_table "facilitation_subcategorywise", primary_key: "sequence", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "id", null: false
    t.string "name", limit: 55
    t.integer "parent_id"
    t.integer "facilitation_amount"
    t.datetime "date_of_updation"
  end

  create_table "facilitation_subcategorywise_countrywise", primary_key: "sequence", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "pref_id"
    t.integer "origin_id"
    t.integer "facilitation_amount"
    t.datetime "date_of_updation"
  end

  create_table "facilitation_subcategorywise_countrywise_companywise", primary_key: "sequence", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "pref_id"
    t.integer "origin_id"
    t.integer "company_id"
    t.integer "facilitation_amount"
    t.datetime "date_of_updation"
  end

  create_table "facilitator_batch", primary_key: ["facilitator_id", "introducee_id"], charset: "latin1", force: :cascade do |t|
    t.integer "facilitator_id", null: false
    t.integer "introducee_id", null: false
    t.string "batch_id", limit: 45, null: false
    t.string "batch_creation_date", limit: 45
    t.string "is_batch_eligible", limit: 2
  end

  create_table "facilitator_batchwise_reward_summary", primary_key: ["facilitator_id", "batch_id"], charset: "latin1", force: :cascade do |t|
    t.integer "facilitator_id", null: false
    t.string "batch_id", limit: 45, null: false
    t.string "total_reward", limit: 45
    t.string "paid_amount", limit: 45
    t.string "is_batch_eligible", limit: 45
    t.datetime "start_date"
    t.datetime "expiration_date"
  end

  create_table "facilitator_buyer", primary_key: "seq_id", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "customer_id", limit: 45
    t.string "customer_company_id", limit: 45
    t.integer "customer_country_id"
    t.string "customer_mobile_no", limit: 45
    t.string "customer_email", limit: 50
    t.integer "facilitator_id"
    t.integer "facilitator_company_id"
    t.integer "facilitator_country_id"
    t.string "facilitator_mobile_no", limit: 45
    t.string "is_confirmed", limit: 10
    t.string "confirm_count", limit: 45
  end

  create_table "facilitator_invitee_transactions", primary_key: ["facilitator_id", "introducee_id", "batch_id", "transaction_id"], charset: "latin1", force: :cascade do |t|
    t.integer "facilitator_id", null: false
    t.integer "introducee_id", null: false
    t.integer "batch_id", null: false
    t.integer "transaction_id", null: false
    t.integer "reward_per_MT"
  end

  create_table "facilitator_invitee_transactions_reward", primary_key: ["facilitator_id", "invitee_id", "transaction_id", "container_id"], charset: "latin1", force: :cascade do |t|
    t.integer "facilitator_id", null: false
    t.integer "invitee_id", null: false
    t.integer "transaction_id", null: false
    t.string "fcl_number", limit: 45, null: false
    t.integer "reward_amount"
    t.string "reward_amount_paid_yn", limit: 45
    t.integer "payment_id"
    t.integer "container_id", null: false
  end

  create_table "facilitator_reward_payment_details", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "facilitator_id"
    t.string "amount_paid", limit: 45
    t.string "bank_name", limit: 45
    t.string "branch_name", limit: 45
    t.string "challan_no", limit: 45
    t.string "date_of_payment", limit: 45
    t.column "status", "enum('pending','approved','rejected')"
    t.string "comments", limit: 500
    t.integer "transaction_id"
    t.integer "introducee_id"
    t.integer "container_id"
  end

  create_table "facilitator_reward_payment_statement", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "payment_id"
    t.string "file_name", limit: 45
    t.string "file_path", limit: 100
    t.datetime "created"
    t.datetime "modified"
  end

  create_table "final_invoice_payment_approval_pending_detail_reports", charset: "latin1", force: :cascade do |t|
    t.string "sales_date"
    t.integer "number_of_days_since_eta_has_passed"
    t.string "company_name"
    t.string "contract_number"
    t.string "material"
    t.string "sale_price"
    t.string "loaded_net_quantity"
    t.string "container_series"
    t.string "container_number"
    t.string "invoice_number"
    t.string "final_invoice_amount"
    t.string "advance_amount_recevied"
    t.string "final_invoice_amount_received"
    t.string "balance_final_invoice_amount"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "final_invoice_payment_pending_detail_reports", charset: "latin1", force: :cascade do |t|
    t.string "sales_date"
    t.integer "number_of_days_since_eta_has_passed"
    t.string "company_name"
    t.string "contract_number"
    t.string "material"
    t.string "sale_price"
    t.string "loaded_net_quantity"
    t.string "container_series"
    t.string "container_number"
    t.string "invoice_number"
    t.string "final_invoice_amount"
    t.string "advance_amount_recevied"
    t.string "final_invoice_amount_received"
    t.string "balance_final_invoice_amount"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "fixation_condition", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "term_text", null: false
    t.column "default", "enum('yes','no')", default: "no", null: false
    t.binary "isactive", limit: 1, default: "b'1'", null: false
    t.integer "extra_days", null: false
    t.integer "value"
    t.string "value_text", limit: 100
    t.string "value_prefix", limit: 100
    t.integer "value1"
    t.string "value1_text", limit: 100
    t.string "value1_prefix", limit: 100
  end

  create_table "fixation_condition_buyer", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "fixation_condition_id", null: false
    t.integer "extra_days", null: false
    t.index ["company_id"], name: "company_id", unique: true
    t.index ["company_id"], name: "company_id_2"
    t.index ["fixation_condition_id"], name: "fixation_condition_id"
  end

  create_table "fixation_condition_buyer_master", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "term_text", null: false
    t.column "default", "enum('yes','no')", default: "no", null: false
    t.binary "isactive", limit: 1, default: "b'1'", null: false
    t.integer "extra_days", null: false
    t.integer "value"
    t.string "value_text", limit: 100
    t.string "value_prefix", limit: 100
    t.integer "value1"
    t.string "value1_text", limit: 100
    t.string "value1_prefix", limit: 100
  end

  create_table "fixation_condition_vendor", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "preference_id", null: false
    t.integer "fixation_condition_id", null: false
    t.integer "extra_days", null: false
    t.index ["company_id", "preference_id"], name: "fixation_condition_index", unique: true
    t.index ["fixation_condition_id"], name: "fixation_condition_id"
    t.index ["preference_id"], name: "preference_id"
  end

  create_table "help_app_videos", id: :integer, charset: "latin1", comment: "how_to_do_videos_backup2", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.string "file"
    t.string "preview_file"
    t.datetime "created_at", null: false
    t.datetime "updated_at"
    t.boolean "login_required", default: false
    t.integer "position"
    t.string "user_type", limit: 45, default: "buyer"
  end

  create_table "how_to_do_videos", id: :integer, charset: "latin1", comment: "how_to_do_videos_backup2", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.string "file"
    t.string "preview_file"
    t.datetime "created_at", null: false
    t.datetime "updated_at"
    t.boolean "login_required", default: false
    t.integer "position"
    t.string "user_type", limit: 45, default: "buyer"
  end

  create_table "how_to_do_videos_backup", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.string "file"
    t.string "preview_file"
    t.datetime "created_at", null: false
    t.datetime "updated_at"
    t.boolean "login_required", default: false
    t.integer "position"
    t.string "user_type", limit: 45, default: "buyer"
  end

  create_table "how_to_do_videos_backup2", id: :integer, charset: "latin1", comment: "how_to_do_videos_backup2", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.string "file"
    t.string "preview_file"
    t.datetime "created_at", null: false
    t.datetime "updated_at"
    t.boolean "login_required", default: false
    t.integer "position"
    t.string "user_type", limit: 45, default: "buyer"
  end

  create_table "incoterms", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "type", limit: 15, null: false
    t.column "default", "enum('yes','no')", default: "no", null: false
    t.binary "only_base_price", limit: 1
    t.binary "isactive", limit: 1, default: "b'1'", null: false
  end

  create_table "incoterms_buyer", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "incoterm_id", null: false
    t.index ["company_id"], name: "company_id", unique: true
    t.index ["incoterm_id"], name: "incoterm_id"
  end

  create_table "incoterms_buyer_master", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "type", limit: 15, null: false
    t.column "default", "enum('yes','no')", default: "no", null: false
    t.binary "isactive", limit: 1, default: "b'1'", null: false
  end

  create_table "incoterms_vendor", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "preference_id", null: false
    t.integer "incoterm_id", null: false
    t.index ["company_id", "preference_id"], name: "incoterms_index", unique: true
    t.index ["incoterm_id"], name: "incoterm_id"
    t.index ["preference_id"], name: "preference_id"
  end

  create_table "introducer_batchwise_reward_summary", primary_key: ["introducer_id", "batch_id"], charset: "latin1", force: :cascade do |t|
    t.integer "introducer_id", null: false
    t.string "batch_id", limit: 45, null: false
    t.string "total_reward", limit: 45
    t.string "paid_amount", limit: 45
    t.string "is_batch_eligible", limit: 1
    t.datetime "start_date"
    t.datetime "expiration_date"
  end

  create_table "introducer_buyer", primary_key: "seq_id", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "customer_id", limit: 45, null: false
    t.string "customer_company_id", limit: 45, null: false
    t.integer "customer_country_id", null: false
    t.string "customer_mobile_no", limit: 30, null: false
    t.string "customer_email", limit: 50, null: false
    t.integer "introducer_id", null: false
    t.integer "introducer_company_id", null: false
    t.integer "introducer_country_id", null: false
    t.string "introducer_mobile_no", limit: 30, null: false
    t.string "is_confirmed", limit: 10, null: false
    t.string "confirm_count", limit: 45
  end

  create_table "introducer_limits", primary_key: "introducer_id", id: :integer, default: nil, charset: "utf8", force: :cascade do |t|
    t.integer "introducer_allowed_limit", null: false
  end

  create_table "introducer_referral_reward", primary_key: ["introducer_id", "introducee_id", "batch_id"], charset: "latin1", force: :cascade do |t|
    t.integer "introducer_id", null: false
    t.integer "introducee_id", null: false
    t.string "batch_id", limit: 45, null: false
    t.string "registration_reward", limit: 45
    t.string "business_reward", limit: 45
    t.string "reg_reward_paid_y_n", limit: 45
    t.string "business_reward_paid_y_n", limit: 45
    t.string "introducee_business_date", limit: 45
    t.string "introducer_busiiness_date", limit: 45
    t.integer "reg_reward_payment_id"
    t.integer "business_reward_payment_id"
    t.string "batch_creation_date", limit: 45
  end

  create_table "introducer_reward_payment_details", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "introducer_id", null: false
    t.string "batch_id", limit: 20
    t.string "amount_paid", limit: 45
    t.string "bank_name", limit: 45
    t.string "branch_name", limit: 45
    t.string "challan_no", limit: 45
    t.string "date_of_payment", limit: 45
    t.column "status", "enum('pending','approved','rejected')", default: "pending", null: false
    t.string "comments", limit: 500
  end

  create_table "introducer_reward_payment_statements", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "payment_id", null: false
    t.string "file_name", limit: 45, null: false
    t.string "file_path", limit: 100
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "invoice_containers", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "invoice_id", null: false
    t.string "container_series", limit: 10
    t.string "container_number", limit: 45, null: false
    t.string "seal_number", limit: 45, null: false
    t.string "loaded_metal_weight", limit: 30, null: false, comment: "material weight in MT"
    t.datetime "created"
    t.datetime "modified"
    t.string "gross_metal_weight", limit: 45
    t.index ["invoice_id"], name: "invoice_id_idx"
  end

  create_table "invoice_format", id: :integer, charset: "utf8", collation: "utf8_unicode_ci", force: :cascade do |t|
    t.integer "organizationId", null: false
    t.string "organizationPrefix", null: false
    t.column "fiscalYearformat", "enum('YY-YY','YYYY')", null: false
    t.column "fiscalYearStart", "enum('January','February','March','April','May','June','July','August','September','October','November','December')", null: false
    t.column "fiscalYearEnd", "enum('January','February','March','April','May','June','July','August','September','October','November','December')", null: false
    t.integer "nextInvoiceNumber", null: false
    t.index ["organizationId"], name: "organizationId"
  end

  create_table "invoices", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "transaction_id", null: false
    t.integer "currency_id", null: false
    t.string "invoice_number", limit: 45, null: false
    t.date "invoice_date"
    t.float "invoice_amount", null: false
    t.string "bill_of_loading_number", limit: 45, null: false
    t.string "bill_of_loading_file", limit: 30, null: false
    t.date "bill_of_loading_date"
    t.integer "submit_to_bank", null: false
    t.integer "is_payment_approved", limit: 1, null: false
    t.integer "req_inv_pay_count", null: false
    t.datetime "created"
    t.datetime "modified"
    t.integer "request_agreement_count"
    t.integer "request_bill_count"
    t.index ["currency_id"], name: "currency_id_idx"
    t.index ["transaction_id"], name: "transaction_id_idx"
  end

  create_table "kyc_doc", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_doc_id", null: false
    t.column "file_type", "enum('vat_certificate','cst_certificate','registration_certificate','iec_certificate','pan','cin_certificate','polution_certificate')", null: false
    t.column "status", "enum('approved','unapproved','disapproved')", default: "unapproved", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["user_doc_id"], name: "user_id"
  end

  create_table "kyc_doc_file", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "kyc_doc_id", null: false
    t.string "file_name", limit: 150, null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["kyc_doc_id"], name: "kyc_doc_id"
  end

  create_table "languages", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 45
    t.datetime "created"
    t.datetime "modified"
  end

  create_table "lme_rate_simulation", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "metal", null: false
    t.integer "preference_id"
    t.string "symbol", null: false
    t.float "rate", limit: 53, null: false
    t.boolean "live_lme_found", default: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "code", limit: 10
    t.string "ref_name", limit: 100
  end

  create_table "metalman_access_roles", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "code", limit: 30
    t.string "name", limit: 55
    t.integer "parentZZ", default: 0
    t.integer "sort_order"
    t.string "urlZZ", limit: 500
    t.datetime "createdZZ"
    t.datetime "modifiedZZ"
    t.integer "isactive", default: 1
  end

  create_table "metalman_access_roles_backup", id: false, charset: "latin1", force: :cascade do |t|
    t.integer "id", default: 0, null: false
    t.string "code", limit: 30
    t.string "name", limit: 55
    t.integer "parentZZ", default: 0
    t.integer "sort_orderZZ"
    t.string "urlZZ", limit: 500
    t.datetime "createdZZ"
    t.datetime "modifiedZZ"
    t.integer "isactive", default: 1
  end

  create_table "metalman_access_roles_format", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "code", limit: 50
    t.string "parent_code", limit: 50
    t.string "name", limit: 200
    t.integer "level", default: 0
    t.string "count", limit: 20
    t.string "url", limit: 500
    t.datetime "modified"
    t.text "helptext"
  end

  create_table "metalman_access_roles_format_backup", id: false, charset: "latin1", force: :cascade do |t|
    t.integer "id", default: 0, null: false
    t.string "code", limit: 50
    t.string "parent_code", limit: 50
    t.string "name", limit: 100
    t.integer "level", default: 0
    t.string "count", limit: 20
    t.string "url", limit: 500
    t.datetime "modified"
  end

  create_table "metalman_departments", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 55
    t.datetime "created"
    t.datetime "modified"
    t.binary "isactive", limit: 1
  end

  create_table "micro_blogs", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.string "file"
    t.datetime "created_at", null: false
    t.datetime "updated_at"
    t.string "user_type", limit: 45, default: "buyer"
    t.string "blogs_for", limit: 100, default: "all", null: false
    t.boolean "all_country_selected", default: false
    t.float "position"
  end

  create_table "micro_blogs_countries", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "micro_blog_id"
    t.integer "country_id"
  end

  create_table "mmi_bank_statements", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "mmi_payment_id", null: false
    t.string "file_name", limit: 45, null: false
    t.string "file_path", limit: 100
    t.column "is_approved", "enum('pending','approved','rejected')", default: "pending", null: false
    t.string "comments", limit: 500
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "mmi_payments", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "purchase_contract_id"
    t.integer "transaction_id", null: false
    t.integer "vendor_invoice_id"
    t.date "payment_date"
    t.float "amount", null: false
    t.string "bank_transaction_number", limit: 55, null: false
    t.string "bank_name", limit: 100, null: false
    t.string "branch_name", limit: 100, null: false
    t.column "payment_type", "enum('advance','final')", default: "advance", null: false
    t.column "status", "enum('pending','approved','rejected')", default: "pending", null: false
    t.text "vendor_rejection_comment"
    t.float "credit"
    t.float "debit"
    t.float "misc_add"
    t.float "misc_sub"
    t.string "other_payments_comments", limit: 500
    t.datetime "created"
    t.datetime "modified"
  end

  create_table "mmi_secondlevel_margin_loader", primary_key: "ID", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "Origin", limit: 100
    t.string "Material", limit: 100
    t.string "Port", limit: 100
    t.integer "Marginin_Dollar"
    t.integer "Marginin_parcentage"
    t.integer "Discount"
    t.integer "Lower_Range"
    t.integer "Upper_Range"
  end

  create_table "mmi_thirdlevel_margin_loader", primary_key: "ID", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "Origin", limit: 100
    t.string "Material", limit: 100
    t.string "Port", limit: 100
    t.string "seller", limit: 100
    t.string "buyer", limit: 100
    t.integer "Marginin_Dollar"
    t.integer "Marginin_parcentage"
    t.integer "Discount"
    t.integer "Lower_Range"
    t.integer "Upper_Range"
  end

  create_table "mmimargin_master", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "origin", null: false
    t.integer "prefference", null: false
    t.integer "port", null: false
    t.float "margin_dollar", null: false
    t.float "margin_percent", null: false
    t.float "discount", null: false
    t.decimal "pref_lower_range_value", precision: 10
    t.decimal "pref_upper_range_value", precision: 10
    t.timestamp "created", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "modified", null: false
    t.binary "is_modified", limit: 1
    t.index ["origin", "prefference", "port"], name: "origin", unique: true
    t.index ["origin", "prefference", "port"], name: "origin_2", unique: true
  end

  create_table "mmimargin_master_map", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "mmi_master_id", null: false
    t.integer "buyer_id", null: false
    t.integer "seller_id", null: false
    t.integer "prefference"
    t.integer "port"
    t.integer "origin"
    t.float "margin_dollar", null: false
    t.float "margin_percent", null: false
    t.float "discount", null: false
    t.decimal "pref_lower_range_value", precision: 10
    t.decimal "pref_upper_range_value", precision: 10
    t.boolean "update_type", default: false, null: false, comment: "0=>'Auto',1=>'manual'"
    t.boolean "lock_status", default: false, null: false, comment: "0=>'not locked',1=>'locked'"
    t.boolean "active_status", default: false, null: false, comment: "0=>'active',1=>'deactive'"
    t.timestamp "created", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.timestamp "updated", null: false
    t.index ["buyer_id"], name: "buyer_id"
    t.index ["margin_dollar"], name: "pref_id"
    t.index ["mmi_master_id"], name: "port_id"
    t.index ["seller_id"], name: "seller_id"
  end

  create_table "mmimargin_transaction", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "buyer_id", null: false
    t.integer "seller_id", null: false
    t.integer "port_id", null: false
    t.integer "pref_id", null: false
    t.string "margin", limit: 50, null: false
    t.column "type", "enum('percent','USD')", null: false
    t.index ["buyer_id"], name: "buyer_id"
    t.index ["port_id"], name: "port_id"
    t.index ["pref_id"], name: "pref_id"
    t.index ["seller_id"], name: "seller_id"
  end

  create_table "mmiuser_company_association", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "mmi_userid", null: false
    t.integer "company_id", null: false
    t.datetime "created", null: false
  end

  create_table "notification_history", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "user_id", limit: 100, null: false
    t.text "data", null: false
    t.string "device_token", limit: 100, null: false
    t.string "os", limit: 100, null: false
    t.text "error", null: false
    t.datetime "created"
  end

  create_table "notification_reports", charset: "latin1", force: :cascade do |t|
    t.string "sent_notification_identifier"
    t.string "sent_notification_type"
    t.json "report"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "notification_templates", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "category", limit: 30, null: false
    t.text "text", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "notifications", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false, comment: "identify group of user who will receive notification"
    t.integer "receiver_id", null: false, comment: "if notification is related to only one user"
    t.integer "model_id", null: false
    t.integer "notification_template_id", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "notifications_settings", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "after_bid_sold_notification", default: 1
    t.integer "bid_status_notification", default: 1
    t.integer "before_bid_end_notification", default: 1
    t.datetime "created"
    t.datetime "modified"
    t.index ["user_id"], name: "user_id_idx"
  end

  create_table "offering_company_selection", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "country_id"
    t.integer "origin_id"
    t.integer "preference_id"
    t.integer "offering_company_id", null: false
    t.decimal "attachement", precision: 10, scale: 2
    t.binary "is_modified", limit: 1
    t.index ["country_id"], name: "country_id"
    t.index ["offering_company_id"], name: "offering_company_id"
    t.index ["origin_id", "preference_id", "country_id"], name: "origin_id", unique: true
    t.index ["preference_id"], name: "preference_id"
  end

  create_table "office_everyday_reports", charset: "latin1", force: :cascade do |t|
    t.datetime "report_date"
    t.integer "no_of_buyer_visited"
    t.integer "no_of_buyer_posted_requirement"
    t.integer "no_of_buyer_brought_on_app"
    t.integer "no_of_container_brought_on_app"
    t.integer "total_quantity_brought_on_app"
    t.integer "no_of_buyer_got_registered"
    t.integer "no_of_buyer_available_in_the_app"
    t.json "data_of_buyer_not_seen_app_last_two_months"
    t.integer "no_of_vendor_visited"
    t.integer "no_of_vendor_posted_offer"
    t.integer "no_of_vendor_sold_on_app"
    t.integer "no_of_container_sold_on_app"
    t.integer "total_quantity_sold_on_app"
    t.integer "no_of_vendor_got_registered"
    t.integer "no_of_vendor_available_in_the_app"
    t.json "data_of_vendor_not_seen_app_last_two_months"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "total_no_requirement"
    t.integer "total_no_offers"
  end

  create_table "origin_country", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "origin_id", null: false
    t.integer "country_id", null: false
    t.index ["country_id"], name: "country_id"
    t.index ["origin_id"], name: "origin_id"
  end

  create_table "origins", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 100, null: false
    t.text "lat"
    t.text "long", null: false
    t.string "alias", limit: 40, null: false
  end

  create_table "other_payments", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "invoice_id", null: false
    t.integer "payment_id", null: false
    t.float "amount", null: false
    t.column "payment_type", "enum('credit','debit','misc_add','misc_subtract')", null: false
    t.string "note", limit: 210, null: false
    t.column "status", "enum('pending','approved','rejected')", default: "pending", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["invoice_id"], name: "invoice_id"
    t.index ["payment_id"], name: "payment_id"
  end

  create_table "package_incoterms", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "package_id", null: false
    t.integer "incoterm_id", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["incoterm_id"], name: "incoterm_id_idx"
    t.index ["package_id"], name: "backage_id_idx"
  end

  create_table "package_media", id: :integer, charset: "latin1", force: :cascade do |t|
    t.column "media_type", "enum('image','video')", default: "image", null: false
    t.string "file_name", null: false
    t.integer "package_id", null: false
    t.column "poster_image", "enum('yes','no')", default: "no", null: false
    t.integer "approve", default: 0, null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["package_id"], name: "package_id"
    t.index ["package_id"], name: "product_id_idx"
  end

  create_table "packages", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "seller_id"
    t.integer "container_size_id", null: false
    t.integer "origin_id", null: false
    t.integer "country_id"
    t.integer "port_id", null: false
    t.integer "packing_id", null: false
    t.string "volume", limit: 50, null: false
    t.string "banner_text"
    t.text "shipment_text"
    t.string "shipment_condition", limit: 100
    t.text "payment_terms"
    t.text "description", null: false
    t.text "modified_desc"
    t.integer "business_organization_id"
    t.text "additional_info"
    t.datetime "created"
    t.datetime "modified"
    t.index ["business_organization_id"], name: "business_organization_id"
    t.index ["container_size_id"], name: "container_size_id_idx"
    t.index ["origin_id"], name: "pkg_origin_id"
    t.index ["packing_id"], name: "packing_id_idx"
    t.index ["port_id"], name: "port_id_idx"
    t.index ["seller_id"], name: "seller_id"
    t.index ["seller_id"], name: "seller_id_2"
  end

  create_table "packings", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 55, null: false
  end

  create_table "payment_statements_buyer", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "payment_id", null: false
    t.string "file_name", limit: 45, null: false
    t.string "file_path", limit: 100
    t.column "is_approved", "enum('pending','approved','rejected')", default: "pending", null: false
    t.string "comments", limit: 500
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "payment_terms", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "term_text", null: false
    t.integer "value", null: false
    t.string "value_text", limit: 100
    t.string "value_prefix", limit: 100
    t.integer "value1"
    t.string "value1_text", limit: 100
    t.string "value1_prefix", limit: 100
    t.integer "value2"
    t.string "value2_text", limit: 100
    t.string "value2_prefix", limit: 100
    t.column "default", "enum('yes','no')", default: "no", null: false
    t.binary "isactive", limit: 1, default: "b'1'", null: false
  end

  create_table "payment_terms_buyer", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "payment_term_id", null: false
    t.index ["company_id"], name: "company_id", unique: true
    t.index ["payment_term_id"], name: "payment_term_id"
  end

  create_table "payment_terms_buyer_master", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "term_text", null: false
    t.integer "value", null: false
    t.string "value_text", limit: 100
    t.string "value_prefix", limit: 100
    t.integer "value1"
    t.string "value1_text", limit: 100
    t.string "value1_prefix", limit: 100
    t.integer "value2"
    t.string "value2_text", limit: 100
    t.string "value2_prefix", limit: 100
    t.column "default", "enum('yes','no')", default: "no", null: false
    t.binary "isactive", limit: 1, default: "b'1'", null: false
  end

  create_table "payment_terms_vendor", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "preference_id", null: false
    t.integer "payment_term_id", null: false
    t.index ["company_id", "preference_id"], name: "payment_terms_index", unique: true
    t.index ["payment_term_id"], name: "payment_term_id"
    t.index ["preference_id"], name: "preference_id"
  end

  create_table "payments", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "transaction_id", null: false
    t.integer "invoice_id", null: false
    t.float "amount", null: false
    t.date "paymentdate"
    t.string "bank_transaction_number", limit: 55, null: false
    t.string "bank_name", limit: 100, null: false
    t.string "branch_name", limit: 100, null: false
    t.column "payment_type", "enum('advance','final')", default: "advance", null: false
    t.column "status", "enum('pending','approved','rejected')", default: "pending", null: false
    t.text "rejection_comment", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["invoice_id"], name: "invoice_id"
    t.index ["transaction_id"], name: "transaction_id_idx"
  end

  create_table "ports", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 100, null: false
    t.text "lat", null: false
    t.text "long", null: false
    t.binary "telex_port_flag", limit: 1
  end

  create_table "preference_setting", id: :integer, charset: "utf8", collation: "utf8_unicode_ci", force: :cascade do |t|
    t.string "validity_min", null: false
    t.string "validity_max", null: false
    t.string "lme_fluctuation_type", limit: 100, null: false
    t.string "lme_fluctuation", limit: 100, null: false
    t.string "currency_fluctuation", limit: 100, null: false
    t.integer "preferences_id", null: false
    t.index ["preferences_id"], name: "preferences_id"
  end

  create_table "preferences", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 55, null: false
    t.integer "parent_id", null: false
    t.binary "is_virgin", limit: 1, default: "b'0'"
    t.integer "category_weightage"
    t.string "prefer_code", limit: 50
    t.string "image", limit: 45, null: false
    t.text "metal_details", null: false
    t.string "mmi_attachment", limit: 5
    t.string "min_price", limit: 50, default: ""
    t.string "max_price", limit: 50
    t.string "usd_min_price", limit: 50
    t.string "usd_max_price", limit: 50, null: false
    t.string "euro_min_price", limit: 50, null: false
    t.string "euro_max_price", limit: 50, null: false
    t.datetime "created"
    t.datetime "modified"
    t.binary "isactive", limit: 1, default: "b'1'", null: false
    t.integer "cash_discount"
    t.integer "is_discount_applicable"
    t.integer "min_commission"
    t.integer "max_commission"
    t.integer "commission_min"
    t.integer "commission_max"
    t.binary "is_commission_applicable", limit: 1, default: "b'1'", null: false
    t.string "hs_code", limit: 30
    t.index ["id"], name: "id"
  end

  create_table "preferences_composition", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "pref_id", null: false
    t.string "composition_name", limit: 45
    t.string "composition_value", limit: 45
    t.integer "sort_order"
    t.index ["pref_id"], name: "pref_id_fk_idx"
  end

  create_table "prefference_attachement", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "sub_cat_id", null: false
    t.decimal "attachement", precision: 4, scale: 2, null: false
    t.timestamp "created", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.index ["company_id", "sub_cat_id"], name: "company_id", unique: true
    t.index ["sub_cat_id"], name: "sub_cat_id"
  end

  create_table "previous_loading_images", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "bid_id", null: false
    t.string "file_name", null: false
    t.integer "approve", default: 0, null: false
    t.index ["bid_id"], name: "bid_id"
  end

  create_table "price_notifications", charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.string "name"
    t.string "phone"
    t.string "email"
    t.json "market_rates"
    t.json "offers_available"
    t.text "msg_text_1"
    t.string "country_code"
    t.string "country"
    t.string "timezone"
    t.integer "country_code_number"
    t.string "currency_name"
    t.string "currency_code"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "send_message_at"
    t.string "send_message_at_ms"
    t.text "message_to_be_sent"
    t.string "notification_type"
    t.date "last_sent_on"
  end

  create_table "product_composition_medias", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "product_id", null: false
    t.string "file_name", limit: 50, null: false
    t.integer "approve", default: 0, null: false
    t.index ["product_id"], name: "product_id"
  end

  create_table "products", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "package_id"
    t.integer "preference_id", null: false
    t.integer "user_id"
    t.float "price"
    t.integer "quantity", null: false
    t.string "quantity_type", limit: 5, null: false
    t.integer "variable_quantity", null: false
    t.string "attachement_lower_limit", limit: 20, default: "0", null: false
    t.string "attachement_upper_limit", limit: 20, default: "0", null: false
    t.text "material_composition"
    t.text "edited_material_composition"
    t.datetime "created"
    t.datetime "modified"
    t.index ["package_id"], name: "package_id_idx"
    t.index ["preference_id"], name: "preference_id_idx"
    t.index ["user_id"], name: "user_id_idx"
  end

  create_table "profile_mandatory_fields", id: :integer, charset: "latin1", force: :cascade do |t|
    t.column "category", "enum('Personal Details','Business Details','KYC Details','Bank Details','Destination Ports','Selling Preferences','Relative Pricing','Team')", null: false
    t.string "field", limit: 50, null: false
    t.column "mandatory", "enum('yes','no')", default: "no", null: false
    t.datetime "created"
    t.datetime "modified"
  end

  create_table "purchase_contract_files", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "purchase_contract_id", null: false
    t.string "file_name", limit: 100, null: false
    t.string "file_path", limit: 500
    t.column "status", "enum('signed','unsigned')", null: false
    t.column "is_approved", "enum('pending','reject','approved')", default: "pending", null: false
    t.string "comments", limit: 500
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["purchase_contract_id"], name: "purchase_contract_id"
  end

  create_table "purchase_contract_format", id: :integer, charset: "utf8", collation: "utf8_unicode_ci", force: :cascade do |t|
    t.integer "organizationId", null: false
    t.string "organizationPrefix", null: false
    t.column "fiscalYearformat", "enum('YY-YY','YYYY')", null: false
    t.column "fiscalYearStart", "enum('January','February','March','April','May','June','July','August','September','October','November','December')", null: false
    t.column "fiscalYearEnd", "enum('January','February','March','April','May','June','July','August','September','October','November','December')", null: false
    t.integer "nextContractNumber", null: false
    t.index ["organizationId"], name: "organizationId"
  end

  create_table "purchase_contracts", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "transaction_id", null: false
    t.integer "company_id", null: false
    t.string "contract_number", null: false
    t.integer "purchase_contract_file_no", null: false
    t.integer "organizationId", null: false
    t.string "unsigned_contract_file", limit: 100, null: false
    t.column "status", "enum('c','nc')", default: "nc", null: false
    t.string "signed_contract_file", limit: 100
    t.integer "signed_copy_approved", default: 0
    t.string "comments", limit: 500
    t.datetime "completion_date"
    t.integer "reminder_count"
    t.datetime "created"
    t.datetime "modified"
    t.string "vendor_sc_file", limit: 100
    t.integer "vendor_sc_file_status", default: 0
    t.integer "vendor_sc_file_approved", default: 0
    t.string "vendor_sc_comments", limit: 500
    t.integer "vendor_sc_reminder_count"
    t.datetime "vendor_sc_received_date"
    t.string "vendor_performainvoice_file", limit: 100
    t.integer "vendor_performainvoice_file_status", default: 0
    t.integer "vendor_performainvoice_file_approved", default: 0
    t.string "vendor_performainvoice_comments", limit: 500
    t.integer "vendor_performainvoice_reminder_count"
    t.datetime "vendor_performainvoice_received_date"
    t.integer "vendor_invoice_reminder_count"
    t.string "vendor_bl_file", limit: 100
    t.integer "vendor_bl_file_status", default: 0
    t.integer "vendor_bl_file_approved", default: 0
    t.datetime "vendor_bl_received_date"
    t.string "shipment_remarks", limit: 500
    t.string "bl_instructions_remarks", limit: 500
    t.index ["company_id"], name: "company_id"
  end

  create_table "purchase_terms_and_conditions", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "business_organization_id", null: false
    t.string "heading", limit: 100, null: false
    t.text "data", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["business_organization_id"], name: "business_organization_id_idx"
  end

  create_table "queue_notifications", charset: "utf8", force: :cascade do |t|
    t.integer "bid_id"
    t.integer "is_sent", default: 0
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.integer "requirement_id"
  end

  create_table "region_country", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "region_id", null: false
    t.integer "country_id", null: false
    t.index ["country_id"], name: "country_id"
    t.index ["region_id"], name: "region_id"
  end

  create_table "regions", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 100, null: false
    t.text "lat"
    t.text "long", null: false
    t.string "alias", limit: 40, null: false
  end

  create_table "report_of_company_details", charset: "latin1", force: :cascade do |t|
    t.string "company_name"
    t.string "origin_country"
    t.text "port_names"
    t.text "preferences"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "request_sent_history", id: :integer, charset: "latin1", force: :cascade do |t|
    t.column "doc_type", "enum('buyer_sales','buyer_advance','buyer_final')", null: false
    t.integer "doc_id", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "requirement_image", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "image_name", null: false
    t.integer "requirement_id", null: false
    t.column "approve", "enum('0','1')", null: false
    t.index ["requirement_id"], name: "requirement_id"
  end

  create_table "requirement_origins", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "origin_id", null: false
    t.integer "requirement_id", null: false
    t.index ["origin_id"], name: "origin_id"
    t.index ["requirement_id"], name: "requirement_id"
  end

  create_table "requirements", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "company_id", null: false
    t.integer "prefference_id", null: false
    t.integer "quantity", null: false
    t.string "quantity_variation", null: false
    t.integer "container_count", null: false
    t.integer "container_size_id", null: false
    t.string "attachement_lower_limit", null: false
    t.string "attachement_upper_limit", null: false
    t.column "price_type", "enum('fixed_price','fixed_lme','range_price','range_lme','open_price','open_lme')", null: false
    t.integer "currency_id", null: false
    t.string "range_start", limit: 20
    t.string "range_end", limit: 20
    t.string "minimum_val", limit: 150
    t.string "validity_in_hours", null: false
    t.column "recurring_requirement", "enum('true','false')", default: "false", null: false
    t.string "recurring_time", limit: 100
    t.string "fix_price_amount", limit: 30
    t.integer "fixation_period"
    t.integer "destination_port_id", null: false
    t.string "shipment_period", null: false
    t.integer "packing_id", null: false
    t.text "LME_type"
    t.string "option", limit: 100, null: false
    t.text "details", null: false
    t.column "details_approval", "enum('0','1')", null: false
    t.string "composition_material", null: false
    t.string "composition_material_file", null: false
    t.column "composition_material_status", "enum('0','1')", null: false
    t.integer "is_auto_approve", limit: 1, default: 0, null: false, comment: "1-True,0-False"
    t.timestamp "created", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "modified", null: false
    t.column "approval_status", "enum('yes','no','pending')", default: "no"
    t.string "approval_comments", limit: 1000
    t.column "availability_status", "enum('expired','finding','available','rejected')"
    t.integer "notified", default: 0
    t.index ["company_id"], name: "company_id"
    t.index ["currency_id"], name: "currency_id"
    t.index ["currency_id"], name: "currency_id_2"
    t.index ["prefference_id"], name: "prefference_id"
    t.index ["prefference_id"], name: "prefference_id_2"
    t.index ["user_id"], name: "user_id"
  end

  create_table "reset_password", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "temporary_code", limit: 10, null: false
    t.column "reset_type", "enum('password','passcode')", null: false
    t.bigint "time_stamp", null: false
    t.index ["user_id"], name: "user_id"
  end

  create_table "roles", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 45
  end

  create_table "rpush_apps", charset: "latin1", force: :cascade do |t|
    t.string "name", null: false
    t.string "environment"
    t.text "certificate"
    t.string "password"
    t.integer "connections", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "type", null: false
    t.string "auth_key"
    t.string "client_id"
    t.string "client_secret"
    t.string "access_token"
    t.datetime "access_token_expiration"
    t.text "apn_key"
    t.string "apn_key_id"
    t.string "team_id"
    t.string "bundle_id"
    t.boolean "feedback_enabled", default: true
  end

  create_table "rpush_feedback", charset: "latin1", force: :cascade do |t|
    t.string "device_token"
    t.timestamp "failed_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "app_id"
    t.index ["device_token"], name: "index_rpush_feedback_on_device_token"
  end

  create_table "rpush_notifications", charset: "latin1", force: :cascade do |t|
    t.integer "badge"
    t.string "device_token"
    t.string "sound"
    t.text "alert"
    t.text "data"
    t.integer "expiry", default: 86400
    t.boolean "delivered", default: false, null: false
    t.timestamp "delivered_at"
    t.boolean "failed", default: false, null: false
    t.timestamp "failed_at"
    t.integer "error_code"
    t.text "error_description"
    t.timestamp "deliver_after"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "alert_is_json", default: false, null: false
    t.string "type", null: false
    t.string "collapse_key"
    t.boolean "delay_while_idle", default: false, null: false
    t.text "registration_ids", size: :medium
    t.integer "app_id", null: false
    t.integer "retries", default: 0
    t.string "uri"
    t.timestamp "fail_after"
    t.boolean "processing", default: false, null: false
    t.integer "priority"
    t.text "url_args"
    t.string "category"
    t.boolean "content_available", default: true, null: false
    t.text "notification"
    t.boolean "mutable_content", default: false, null: false
    t.string "external_device_id"
    t.string "thread_id"
    t.boolean "dry_run", default: false, null: false
    t.boolean "sound_is_json", default: false
    t.index ["delivered", "failed", "processing", "deliver_after", "created_at"], name: "index_rpush_notifications_multi"
  end

  create_table "sales_contract_files", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "sales_contract_id", null: false
    t.string "file_name", limit: 100, null: false
    t.column "status", "enum('signed','unsigned')", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["sales_contract_id"], name: "sales_contract_id"
  end

  create_table "sales_contract_format", id: :integer, charset: "utf8", collation: "utf8_unicode_ci", force: :cascade do |t|
    t.integer "organizationId", null: false
    t.string "organizationPrefix", null: false
    t.column "fiscalYearformat", "enum('YY-YY','YYYY')", null: false
    t.column "fiscalYearStart", "enum('January','February','March','April','May','June','July','August','September','October','November','December')", null: false
    t.column "fiscalYearEnd", "enum('January','February','March','April','May','June','July','August','September','October','November','December')", null: false
    t.integer "nextContractNumber", null: false
    t.index ["organizationId"], name: "organizationId"
  end

  create_table "sales_contracts", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "transaction_id", null: false
    t.string "contract_number", null: false
    t.integer "sales_contract_file_no", null: false
    t.integer "organizationId", null: false
    t.string "unsigned_contract_file", limit: 100, null: false
    t.string "signed_contract_file", limit: 100, null: false
    t.string "otp", limit: 200
    t.text "otp_response", size: :long
    t.string "nexmo_request_id", limit: 100, null: false
    t.string "nexmo_event_id", limit: 100, null: false
    t.column "approve", "enum('0','1','2')", default: "0", null: false
    t.integer "is_agreed", null: false
    t.integer "request_again", null: false
    t.integer "request_payment_again", null: false
    t.datetime "created"
    t.datetime "modified"
    t.string "cancelreason", limit: 100
    t.datetime "otp_date"
    t.index ["transaction_id"], name: "transaction_id_idx"
  end

  create_table "security_question", id: :integer, charset: "latin1", force: :cascade do |t|
    t.text "question", null: false
  end

  create_table "sent_notifications", charset: "utf8", force: :cascade do |t|
    t.integer "user_id"
    t.string "communication_channel"
    t.string "sent_notification_type"
    t.string "sent_notification_subject"
    t.text "sent_notification_content"
    t.date "sent_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "user_name"
    t.string "sent_notification_identifier"
  end

  create_table "shipment_condition", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "term_text", null: false
    t.column "default", "enum('yes','no')", default: "no", null: false
    t.binary "isactive", limit: 1, default: "b'1'", null: false
    t.integer "extra_days", null: false
    t.integer "value"
    t.string "value_text", limit: 100
    t.string "value_prefix", limit: 100
    t.integer "value1"
    t.string "value1_text", limit: 100
    t.string "value1_prefix", limit: 100
  end

  create_table "shipment_condition_buyer", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "shipment_condition_id", null: false
    t.integer "extra_days", null: false
    t.index ["company_id"], name: "company_id", unique: true
    t.index ["shipment_condition_id"], name: "shipment_condition_id"
  end

  create_table "shipment_condition_buyer_master", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "term_text", null: false
    t.integer "days", null: false
    t.column "default", "enum('yes','no')", default: "no", null: false
    t.binary "isactive", limit: 1, default: "b'1'", null: false
    t.integer "extra_days", null: false
    t.integer "value"
    t.string "value_text", limit: 100
    t.string "value_prefix", limit: 100
    t.integer "value1"
    t.string "value1_text", limit: 100
    t.string "value1_prefix", limit: 100
  end

  create_table "shipment_condition_vendor", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "preference_id", null: false
    t.integer "shipment_condition_id", null: false
    t.integer "extra_days", null: false
    t.index ["company_id", "preference_id"], name: "shipment_condition_index", unique: true
    t.index ["preference_id"], name: "preference_id"
    t.index ["shipment_condition_id"], name: "shipment_condition_id"
  end

  create_table "shipping_companies", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "name", limit: 100, null: false
    t.string "url", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "shipping_files", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "shipping_id", null: false
    t.string "file_name", limit: 45, null: false
    t.string "file_path", limit: 500
    t.column "file_category", "enum('loading','weightment')", null: false
    t.string "file_type", limit: 45, null: false
    t.string "load_stage", limit: 50, default: "Others"
    t.column "doc_type", "enum('1','2','3')"
    t.integer "container_id", null: false
    t.column "status", "enum('unapproved','approved')", default: "unapproved", null: false
    t.string "comments", limit: 500
    t.datetime "created"
    t.datetime "modified"
    t.index ["shipping_id"], name: "shipping_id_idx"
  end

  create_table "shippings", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "invoice_id", null: false
    t.text "container_numbers"
    t.string "seal_number", limit: 45
    t.integer "shipping_company_id", null: false
    t.string "loading_port", limit: 45, null: false
    t.string "destination_port", limit: 45, null: false
    t.date "date_of_departure"
    t.date "date_of_arrival"
    t.integer "is_completed", limit: 1, null: false
    t.datetime "created"
    t.datetime "modified"
    t.string "vessel", limit: 100
    t.string "voyage", limit: 100
    t.string "ocean_freight", limit: 30
    t.string "final_destination_port", limit: 30
    t.date "cut_off_date"
    t.date "shipped_on_board_date"
    t.string "product_desc_extra", limit: 100
    t.string "loading_port_actualName", limit: 100
    t.date "load_by_date_planning"
    t.column "shipment_booking_done", "enum('yes','no')"
    t.index ["invoice_id"], name: "invoice_id_idx"
    t.index ["shipping_company_id"], name: "shipping_company_id"
  end

  create_table "subcategory_country_cash_discount", primary_key: ["pref_id", "origin_id"], charset: "utf8", force: :cascade do |t|
    t.integer "pref_id", null: false
    t.integer "origin_id", null: false
    t.integer "cash_discount"
    t.integer "total_cash_discount"
    t.integer "is_modified"
    t.integer "is_cash_discount_applicable"
  end

  create_table "subcategory_country_commission", primary_key: ["pref_id", "origin_id", "type_id"], charset: "utf8", force: :cascade do |t|
    t.integer "pref_id", null: false
    t.integer "origin_id", null: false
    t.integer "type_id", null: false
    t.integer "min_commission"
    t.integer "max_commission"
    t.integer "total_min_commission"
    t.integer "total_max_commission"
    t.integer "is_commission_applicable"
    t.integer "is_modified"
  end

  create_table "subcategory_country_limit", primary_key: ["pref_id", "origin_id", "type_id"], charset: "latin1", force: :cascade do |t|
    t.integer "pref_id", null: false
    t.integer "origin_id", null: false
    t.integer "type_id", null: false
    t.integer "upper_limit"
    t.integer "lower_limit"
    t.integer "upper_price"
    t.integer "lower_price"
    t.integer "is_modified"
  end

  create_table "subcategory_country_user_cash_discount", primary_key: ["pref_id", "origin_id", "user_id"], charset: "utf8", comment: nil, force: :cascade do |t|
    t.integer "pref_id", null: false
    t.integer "origin_id", null: false
    t.integer "user_id", null: false
    t.integer "cash_discount"
    t.integer "total_cash_discount"
    t.integer "is_modified"
    t.integer "is_cash_discount_applicable"
  end

  create_table "subcategory_country_user_commission", primary_key: ["pref_id", "origin_id", "type_id", "user_id"], charset: "utf8", comment: nil, force: :cascade do |t|
    t.integer "pref_id", null: false
    t.integer "origin_id", null: false
    t.integer "type_id", null: false
    t.integer "user_id", null: false
    t.integer "min_commission"
    t.integer "max_commission"
    t.integer "total_min_commission"
    t.integer "total_max_commission"
    t.integer "is_commission_applicable"
    t.integer "is_modified"
  end

  create_table "subcategory_country_user_limit", primary_key: ["pref_id", "origin_id", "user_id", "type_id"], charset: "latin1", force: :cascade do |t|
    t.integer "pref_id", null: false
    t.integer "origin_id", null: false
    t.integer "user_id", null: false
    t.integer "type_id", null: false
    t.integer "upper_limit"
    t.integer "lower_limit"
    t.integer "upper_price"
    t.integer "lower_price"
    t.integer "is_modified"
  end

  create_table "tell_afriend", primary_key: "seq_id", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "customer_name", limit: 45, null: false
    t.string "customer_company", limit: 45, null: false
    t.integer "customer_country_id", null: false
    t.string "customer_mobile_no", limit: 30, null: false
    t.string "customer_email", limit: 50, null: false
    t.integer "introducer_id", null: false
    t.integer "introducer_company_id", null: false
    t.integer "is_emailsent", limit: 1, null: false
    t.integer "is_onboarded", limit: 1, null: false
    t.integer "customer_company_id"
  end

  create_table "tell_friend_limits", primary_key: "referer_id", id: :integer, default: nil, charset: "utf8", force: :cascade do |t|
    t.integer "referer_allowed_limit", null: false
  end

  create_table "temp_company_data", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "user_id", null: false
    t.text "company_address", null: false
    t.integer "country_id", null: false
    t.string "city_name", limit: 100, null: false
    t.string "zip", limit: 50, null: false
    t.string "website", limit: 100
    t.index ["company_id", "user_id"], name: "company_user_id", unique: true
    t.index ["user_id"], name: "user_id"
  end

  create_table "terms_and_conditions", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "business_organization_id", null: false
    t.string "heading", limit: 100, null: false
    t.text "data", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["business_organization_id"], name: "business_organization_id_idx"
  end

  create_table "test", id: false, charset: "utf8", collation: "utf8_unicode_ci", force: :cascade do |t|
    t.integer "id", null: false
    t.integer "name", null: false
    t.string "phone", limit: 200, null: false
  end

  create_table "test_main_script", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "origin", null: false
    t.integer "preference", null: false
    t.integer "port", null: false
    t.string "margin", limit: 50, null: false
  end

  create_table "test_script", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "buyer_id", null: false
    t.integer "seller_id", null: false
    t.integer "port_id", null: false
    t.integer "pref_id", null: false
    t.string "margin", limit: 50, null: false
  end

  create_table "text_date_file_component_details", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "text_label", limit: 50, null: false
    t.string "text_dom_id", limit: 25, null: false
    t.string "date_label", limit: 50
    t.string "date_dom_id", limit: 25
    t.string "file_label", limit: 50
    t.string "file_dom_id", limit: 25
    t.column "default_selected", "enum('true','false')", default: "false", null: false
    t.column "required", "enum('true','false')", default: "false", null: false
    t.integer "position", default: 0
  end

  create_table "text_file_component_details", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "text_label", limit: 50, null: false
    t.string "text_dom_id", limit: 25, null: false
    t.string "file_label", limit: 50
    t.string "file_dom_id", limit: 25
    t.column "default_selected", "enum('true','false')", default: "false", null: false
    t.column "required", "enum('true','false')", default: "false", null: false
    t.integer "position", default: 0
  end

  create_table "transactions", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "users_bid_id", null: false
    t.integer "company_id", null: false
    t.integer "step_completed", null: false
    t.string "steps_track", limit: 500
    t.integer "total_steps", default: 8
    t.integer "port_id", null: false
    t.float "relative_price", null: false
    t.datetime "created"
    t.datetime "modified"
    t.integer "vendor_step_completed"
    t.string "vendor_steps_track", limit: 500
    t.integer "vendor_total_steps", default: 11
    t.datetime "vendor_modified"
    t.integer "buyer_inco_key"
    t.string "buyer_inco_val", limit: 10
    t.integer "buyer_inco_only_base"
    t.integer "buyer_shipping_val"
    t.string "buyer_shipping_text", limit: 100
    t.integer "buyer_shipping_extra"
    t.integer "buyer_advance_val"
    t.string "buyer_advance_text", limit: 100
    t.integer "buyer_fixation_val"
    t.string "buyer_fixation_text", limit: 100
    t.integer "buyer_fixation_extra"
    t.string "buyer_attachment", limit: 100
    t.integer "vendor_inco_key"
    t.string "vendor_inco_val", limit: 10
    t.integer "vendor_inco_only_base"
    t.integer "vendor_shipping_val"
    t.string "vendor_shipping_text", limit: 100
    t.integer "vendor_shipping_extra"
    t.integer "vendor_advance_val"
    t.string "vendor_advance_text", limit: 100
    t.integer "vendor_fixation_val"
    t.string "vendor_fixation_text", limit: 100
    t.integer "vendor_fixation_extra"
    t.string "vendor_attachment", limit: 100
    t.index ["company_id"], name: "company_id_idx"
    t.index ["users_bid_id"], name: "users_bid_id_idx"
  end

  create_table "user_analytic", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "access_time", limit: 150, null: false
    t.text "analytic_json", null: false
    t.index ["user_id"], name: "user_id"
    t.index ["user_id"], name: "user_id_2"
  end

  create_table "user_doc", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "company_id", null: false
    t.string "vat_number", limit: 50
    t.string "vat_certificate"
    t.string "cst_number", limit: 50
    t.string "cst_certificate"
    t.string "excise_registration_number", limit: 50
    t.string "registration_certificate"
    t.string "iec_code", limit: 50
    t.string "iec_certificate"
    t.string "pan_number", limit: 50
    t.string "pan"
    t.string "cin_number", limit: 50
    t.string "cin_certificate"
    t.string "pollution_number", limit: 50
    t.string "polution_certificate"
    t.string "validity", limit: 50
    t.string "other_doc"
    t.datetime "last_notification_sent", null: false
    t.index ["company_id"], name: "company_id"
    t.index ["user_id"], name: "user_id"
  end

  create_table "user_security_question", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "question_id", null: false
    t.text "reply", null: false
    t.index ["question_id"], name: "question_id"
    t.index ["user_id"], name: "user_id"
  end

  create_table "user_security_question_status", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "question_status_count", null: false
  end

  create_table "user_timezone_communications", charset: "latin1", force: :cascade do |t|
    t.string "communication_type"
    t.string "name"
    t.string "business_type"
    t.integer "user_id"
    t.text "subject"
    t.binary "message", size: :long
    t.string "email"
    t.string "phone"
    t.string "device_type"
    t.text "device_id"
    t.text "device_token"
    t.string "country"
    t.string "country_code"
    t.string "timezone"
    t.boolean "sent", default: false
    t.datetime "sent_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "new_email_layout", default: false
    t.string "communication_identifier"
    t.integer "notification_time"
    t.boolean "send_with_other", default: false
    t.string "template_id", limit: 45
    t.string "header", limit: 45
  end

  create_table "users", id: :integer, charset: "latin1", force: :cascade do |t|
    t.column "rating", "enum('positive','negative','unknown')", default: "unknown", null: false
    t.string "name", limit: 45
    t.string "phone", limit: 30, null: false
    t.text "direct_phone"
    t.string "email", limit: 55
    t.string "alternate_email", limit: 55
    t.string "token", limit: 30
    t.string "pass_code", limit: 50
    t.string "password", limit: 45
    t.string "device_id", limit: 150
    t.integer "country_id"
    t.integer "currency_id"
    t.integer "language_id"
    t.integer "company_id"
    t.integer "is_bidder", limit: 1
    t.integer "bidder_power_transfer", default: 0, null: false
    t.column "bidder_aproval", "enum('0','1','NA')"
    t.column "view_offer_permission", "enum('y','n')", default: "y", null: false
    t.column "active_status", "enum('active','inactive','blocked','requested','new')", default: "inactive", null: false
    t.string "profile_pic", limit: 30
    t.string "designation", limit: 45
    t.string "port_id", limit: 100
    t.string "city", limit: 100
    t.string "website", limit: 100
    t.string "company_logo", limit: 45
    t.text "company_address"
    t.string "associate_org_id", limit: 50
    t.integer "business_type_id"
    t.text "additional_info"
    t.column "terms_conditions", "enum('propose','agree','disagree')", default: "propose"
    t.string "otp", limit: 20
    t.column "otp_status", "enum('success','failure')"
    t.text "otp_response", size: :long
    t.string "nexmo_request_id", limit: 100
    t.string "nexmo_event_id", limit: 100
    t.text "requested_data"
    t.datetime "created"
    t.datetime "modified"
    t.boolean "allow_update_device_id", default: false
    t.boolean "offer_and_requirement_price_notification", default: true
    t.string "cancelPassword", limit: 100
    t.string "last_logged_in", limit: 45
    t.integer "details_request_count", default: 0, null: false
    t.integer "otp_count", default: 0
    t.binary "is_mmi_user", limit: 1
    t.index ["associate_org_id"], name: "organization_id_idx"
    t.index ["business_type_id"], name: "bussiness_type_id_idx"
    t.index ["company_id"], name: "company_id_idx"
    t.index ["country_id"], name: "country_id_idx"
    t.index ["currency_id"], name: "currency_id_idx"
    t.index ["language_id"], name: "language_id_idx"
  end

  create_table "users_bank_details", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "company_id", null: false
    t.string "bank_name", limit: 100, null: false
    t.string "branch_name", limit: 100, null: false
    t.string "branch_code", limit: 100, null: false
    t.string "branch_address", limit: 100, null: false
    t.string "ifdc_code", limit: 100, null: false
    t.string "swift_code", limit: 100, null: false
    t.string "acc_number", limit: 100, null: false
    t.string "IBAN_number", limit: 100, null: false
    t.string "acc_name", limit: 55, null: false
    t.column "approval_status", "enum('approved','unapproved','disapproved')", default: "unapproved", null: false
    t.datetime "last_notification_sent", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["company_id"], name: "company_id"
    t.index ["user_id"], name: "user_id"
  end

  create_table "users_bid_lme", id: { type: :integer, unsigned: true }, charset: "latin1", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "bid_id", null: false
    t.string "total_amount", limit: 100, null: false
    t.string "bid_time", limit: 50, null: false
    t.index ["bid_id"], name: "bid_id"
    t.index ["user_id"], name: "user_id"
  end

  create_table "users_bids", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "bid_id", null: false
    t.float "bid_amount", limit: 53, null: false
    t.integer "bid_quantity", null: false
    t.string "quantity_type", limit: 5, default: "MT"
    t.float "auto_increment_upto", null: false
    t.float "increment_by", null: false
    t.integer "margin", null: false
    t.integer "revision_count", default: 0, null: false
    t.column "status", "enum('won','lost','on_going')", default: "on_going"
    t.column "dismiss_status", "enum('0','1')", default: "0", null: false
    t.column "fixed_lme_status", "enum('0','1')", default: "0", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["bid_id"], name: "bid_id_idx"
    t.index ["user_id"], name: "user_id_idx"
  end

  create_table "users_bids_revision_archive", id: false, charset: "latin1", force: :cascade do |t|
    t.integer "id", null: false
    t.integer "user_id"
    t.integer "bid_id", null: false
    t.float "bid_amount", limit: 53, null: false
    t.integer "bid_quantity", null: false
    t.string "quantity_type", limit: 5, default: "MT"
    t.float "auto_increment_upto", null: false
    t.float "increment_by", null: false
    t.integer "margin", null: false
    t.integer "revision_count", default: 0, null: false
    t.column "status", "enum('won','lost','on_going')", default: "on_going"
    t.column "dismiss_status", "enum('0','1')", default: "0", null: false
    t.column "fixed_lme_status", "enum('0','1')", default: "0", null: false
    t.datetime "created"
    t.datetime "modified"
  end

  create_table "users_emails", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "email_id", null: false
    t.boolean "is_bookmarked", default: false, null: false
    t.boolean "is_archived", default: false, null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["email_id"], name: "usr_email_id_idx"
    t.index ["user_id"], name: "map_user_id_idx"
  end

  create_table "users_mac_addresses", charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.json "mac_address"
    t.string "email"
    t.string "name"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "login_otp", limit: 10
    t.datetime "login_at"
  end

  create_table "users_preferences", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "company_id", null: false
    t.integer "preference_id"
    t.column "business_type", "enum('buy','sell')", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["company_id"], name: "company_id"
    t.index ["preference_id"], name: "preference_id_idx"
    t.index ["user_id"], name: "user_id_idx"
  end

  create_table "users_preferences_facilitator_actual", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "company_id", null: false
    t.integer "preference_id"
    t.column "business_type", "enum('buy','sell')", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["company_id"], name: "company_id"
    t.index ["preference_id"], name: "preference_id_idx"
    t.index ["user_id"], name: "user_id_idx"
  end

  create_table "users_preferences_origins", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "users_preference_id", null: false
    t.integer "origin_id", null: false
    t.integer "priority_level", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["origin_id"], name: "origin_id_idx"
    t.index ["users_preference_id"], name: "users_preference_id_idx"
  end

  create_table "users_preferences_origins_temp", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "users_preference_id", null: false
    t.integer "origin_id", null: false
    t.integer "priority_level", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["users_preference_id"], name: "users_preference_id"
  end

  create_table "users_preferences_ports", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "users_preference_id", null: false
    t.integer "port_id", null: false
    t.integer "priority_level", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["port_id"], name: "port_id_idx"
    t.index ["users_preference_id"], name: "users_preference_id_idx"
  end

  create_table "users_preferences_ports_temp", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.string "port_id", limit: 100
    t.column "status", "enum('add','delete')", default: "add", null: false
    t.column "approval", "enum('pending','approve','reject')", default: "pending", null: false
    t.datetime "created"
    t.datetime "modified"
  end

  create_table "users_preferences_temp", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "company_id", null: false
    t.integer "preference_id"
    t.column "status", "enum('add','delete')", default: "add", null: false
    t.column "approval", "enum('pending','approve')", default: "pending", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["user_id"], name: "user_id"
  end

  create_table "users_roles", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "role_id", null: false
    t.column "status", "enum('approved','pending')", default: "pending"
    t.datetime "created"
    t.datetime "modified"
    t.index ["role_id"], name: "role_id_idx"
    t.index ["user_id"], name: "user_id_idx"
  end

  create_table "validities", id: :integer, charset: "utf8", force: :cascade do |t|
    t.string "name"
    t.string "value"
    t.datetime "created_at", null: false
    t.datetime "updated_at"
  end

  create_table "vendor_attachments", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "email_id", null: false
    t.string "file_name", limit: 45, null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["email_id"], name: "email_id"
  end

  create_table "vendor_bank_common_fields", id: :integer, charset: "latin1", force: :cascade do |t|
    t.text "field_label", null: false
    t.column "required", "enum('yes','no')", default: "no", null: false
    t.integer "col_order"
  end

  create_table "vendor_bank_data", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "vendor_bank_id", null: false
    t.integer "field_id", null: false
    t.column "field_type", "enum('common','additional','intermediate')", null: false
    t.text "field_value", null: false
    t.index ["vendor_bank_id", "field_id", "field_type"], name: "vendor_bank_id", unique: true
    t.index ["vendor_bank_id", "field_id", "field_type"], name: "vendor_bank_id_2", unique: true
    t.index ["vendor_bank_id"], name: "vendor_id"
  end

  create_table "vendor_bank_others_fields", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "country_id", null: false
    t.text "field_label", null: false
    t.column "required", "enum('yes','no')", default: "yes", null: false
    t.column "field_type", "enum('additional','intermediate')", default: "additional", null: false
    t.integer "is_deleted", null: false
    t.integer "priority", default: 1, null: false
    t.index ["country_id"], name: "country_id"
    t.index ["country_id"], name: "country_id_2"
    t.index ["country_id"], name: "country_id_3"
  end

  create_table "vendor_banks", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "vendor_id"
    t.integer "company_id", null: false
    t.boolean "approve", default: false, null: false
    t.column "display", "enum('yes','no')", default: "yes", null: false
    t.column "default_bank", "enum('0','1')", default: "0", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["company_id"], name: "company_id"
    t.index ["vendor_id"], name: "vendor_id"
  end

  create_table "vendor_business_address", id: :integer, charset: "utf8", collation: "utf8_unicode_ci", force: :cascade do |t|
    t.column "location_type", "enum('SCRAP YARD LOCATION','TRADING OFFICE ADDRESS','FACTORY LOCATION')", null: false
    t.string "address", null: false
    t.string "city", null: false
    t.integer "country_id", null: false
    t.string "zip", null: false
    t.string "phone", null: false
    t.integer "company_business_type_tag_id", null: false
    t.index ["company_business_type_tag_id"], name: "company_business_type_id"
    t.index ["country_id"], name: "country_id"
  end

  create_table "vendor_business_type", id: :integer, charset: "utf8", collation: "utf8_unicode_ci", force: :cascade do |t|
    t.integer "parent_id", default: 0, null: false
    t.string "business_type", null: false
    t.column "approved", "enum('0','1')", null: false
  end

  create_table "vendor_business_type_company_tag", id: :integer, charset: "utf8", collation: "utf8_unicode_ci", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "user_id"
    t.integer "business_type_id", null: false
    t.column "country_count", "enum('1','2')", null: false, comment: "2 for multinational company and 1 for company running business in single country"
    t.index ["business_type_id"], name: "business_type_id"
    t.index ["company_id"], name: "company_id"
    t.index ["user_id"], name: "user_id"
  end

  create_table "vendor_company_data", charset: "latin1", force: :cascade do |t|
    t.string "company"
    t.string "city"
    t.string "country"
    t.string "rating"
    t.string "total_number_registered_users"
    t.string "bidder_name"
    t.string "bidder_status"
    t.string "bidder_mobile"
    t.string "bidder_email"
    t.string "bidder_rating"
    t.string "bidder_passcode"
    t.string "bidder_first_registered_on"
    t.string "bidder_last_viewed_on"
    t.json "team_members"
    t.text "team_members_text"
    t.text "ports"
    t.json "preferences"
  end

  create_table "vendor_country_component_details", id: :integer, charset: "latin1", force: :cascade do |t|
    t.column "component_table", "enum('text_file_component_details','text_date_file_component_details')", null: false
    t.integer "component_table_id", null: false
    t.integer "country_component_id", null: false
  end

  create_table "vendor_countryport", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "country", null: false
    t.integer "ports", null: false
    t.integer "seller_id", null: false
    t.column "status", "enum('positive','negative','neutral')", default: "neutral", null: false
    t.column "approval", "enum('pending','approved','rejected')", default: "pending"
    t.datetime "created"
    t.datetime "modified"
    t.index ["country"], name: "country"
    t.index ["ports"], name: "ports"
    t.index ["seller_id"], name: "seller_id"
  end

  create_table "vendor_countryport_relative_pricing", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "ports", null: false
    t.integer "seller_id", null: false
    t.column "container_type", "enum('20FT','40FT')", default: "20FT", null: false
    t.integer "pref_id"
    t.float "price", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["ports"], name: "ports"
    t.index ["seller_id"], name: "seller_id"
  end

  create_table "vendor_countryport_relative_pricing_tmp", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "ports", null: false
    t.integer "seller_id", null: false
    t.column "container_type", "enum('20FT','40FT')", default: "20FT", null: false
    t.integer "pref_id"
    t.float "price", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["ports"], name: "ports"
    t.index ["seller_id"], name: "seller_id"
  end

  create_table "vendor_courier_details", primary_key: "courier_id", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "container_id", null: false
    t.integer "purchase_contract_id"
    t.integer "transaction_id"
    t.column "courier_sent_through", "enum('direct','bank','telex','courier')"
    t.integer "courier_company_id"
    t.string "other_courier_company", limit: 50
    t.string "courier_number", limit: 100
    t.date "courier_date"
    t.column "is_approved", "enum('pending','approved','rejected')", default: "pending", null: false
    t.string "comments", limit: 500
    t.column "acknowledgement", "enum('yes','no')", default: "no"
    t.column "cargo_released", "enum('yes','no')", default: "no"
    t.integer "courier_reminder_count"
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "vendor_courier_doc_files", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "container_id"
    t.integer "courier_id"
    t.column "doc_type", "enum('direct','bank','telex','courier')"
    t.string "file_name", limit: 100
    t.string "file_path", limit: 500
    t.column "is_approved", "enum('pending','approved','rejected')", default: "pending", null: false
    t.string "comments", limit: 500
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "vendor_doc_files", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "container_id"
    t.integer "doc_type", null: false
    t.column "upload_type", "enum('copy','original')", null: false
    t.string "file_name", limit: 100
    t.string "file_path", limit: 500
    t.column "is_approved", "enum('pending','approved','rejected')", default: "pending", null: false
    t.string "comments", limit: 500
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "vendor_doc_master", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "doc_name", limit: 100, null: false
    t.string "original_doc_name", limit: 100
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.column "type", "enum('fob','cif','both')", default: "both"
    t.integer "sort_order", default: 100
    t.binary "isActive", limit: 1, default: "b'1'"
  end

  create_table "vendor_doc_master_countrywise", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "doc_type_id", null: false
    t.integer "country_id", null: false
    t.string "local_doc_name", limit: 100
    t.string "local_original_doc_name", limit: 100
    t.column "required", "enum('0','1')", default: "1", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.binary "isActive", limit: 1, default: "b'1'"
  end

  create_table "vendor_docs_by_country", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "doc_id", null: false
    t.integer "country_id", null: false
    t.string "local_doc_name", limit: 100
    t.string "local_original_doc_name", limit: 100
    t.column "required", "enum('0','1')", default: "1", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "vendor_emails", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "metalman_department_id"
    t.integer "sender_id"
    t.integer "receiver_id"
    t.integer "parent_id"
    t.string "subject", null: false
    t.text "message", null: false
    t.boolean "is_read", default: false, null: false
    t.datetime "created"
    t.datetime "modified"
    t.boolean "is_read_by_admin", default: false
  end

  create_table "vendor_introducer", primary_key: "seq_id", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "customer_id", limit: 45, null: false
    t.string "customer_company_id", limit: 45, null: false
    t.integer "customer_country_id", null: false
    t.string "customer_mobile_no", limit: 30, null: false
    t.string "customer_email", limit: 50, null: false
    t.integer "introducer_id", null: false
    t.integer "introducer_company_id", null: false
    t.integer "introducer_country_id", null: false
    t.string "introducer_mobile_no", limit: 30, null: false
    t.string "is_confirmed", limit: 10, null: false
    t.string "confirm_count", limit: 45
  end

  create_table "vendor_introducer_batchwise_reward_summary", primary_key: ["introducer_id", "batch_id"], charset: "latin1", force: :cascade do |t|
    t.integer "introducer_id", null: false
    t.string "batch_id", limit: 45, null: false
    t.string "total_reward", limit: 45
    t.string "paid_amount", limit: 45
    t.string "is_batch_eligible", limit: 1
    t.datetime "start_date"
    t.datetime "expiration_date"
  end

  create_table "vendor_introducer_limits", primary_key: "introducer_id", id: :integer, default: nil, charset: "utf8", force: :cascade do |t|
    t.integer "introducer_allowed_limit", null: false
  end

  create_table "vendor_introducer_referral_reward", primary_key: ["introducer_id", "introducee_id", "batch_id"], charset: "latin1", force: :cascade do |t|
    t.integer "introducer_id", null: false
    t.integer "introducee_id", null: false
    t.string "batch_id", limit: 45, null: false
    t.string "registration_reward", limit: 45
    t.string "business_reward", limit: 45
    t.string "reg_reward_paid_y_n", limit: 45
    t.string "business_reward_paid_y_n", limit: 45
    t.string "introducee_business_date", limit: 45
    t.string "introducer_busiiness_date", limit: 45
    t.integer "reg_reward_payment_id"
    t.integer "business_reward_payment_id"
    t.string "batch_creation_date", limit: 45
  end

  create_table "vendor_introducer_reward_payment_details", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "introducer_id", null: false
    t.string "batch_id", limit: 20
    t.string "amount_paid", limit: 45
    t.string "bank_name", limit: 45
    t.string "branch_name", limit: 45
    t.string "challan_no", limit: 45
    t.string "date_of_payment", limit: 45
    t.column "status", "enum('pending','approved','rejected')", default: "pending", null: false
    t.string "comments", limit: 500
  end

  create_table "vendor_introducer_reward_payment_statements", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "payment_id", null: false
    t.string "file_name", limit: 45, null: false
    t.string "file_path", limit: 100
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "vendor_invoice_files", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "purchase_contract_id"
    t.integer "invoice_id"
    t.column "doc_type", "enum('performa','actual')", default: "performa"
    t.string "file_name", limit: 100, null: false
    t.column "status", "enum('signed','unsigned')", default: "unsigned", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["purchase_contract_id"], name: "purchase_contract_id"
  end

  create_table "vendor_invoices", primary_key: "invoice_id", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "purchase_contract_id"
    t.string "invoice_number", limit: 100
    t.date "invoice_date"
    t.column "status", "enum('pending','approved','rejected')", default: "pending", null: false
    t.string "comments", limit: 500
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "vendor_kyc_doc", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "vendor_id"
    t.integer "company_id", null: false
    t.integer "field_id", null: false
    t.string "text_value", limit: 50, null: false
    t.string "date_value", limit: 50, null: false
    t.column "component_table", "enum('text_file_component_details','text_date_file_component_details')", null: false
    t.column "status", "enum('approved','unapproved','disapproved')", default: "unapproved", null: false
    t.column "display", "enum('yes','no')", default: "yes", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["company_id"], name: "company_id"
    t.index ["vendor_id"], name: "user_id"
  end

  create_table "vendor_kyc_doc_file", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "kyc_doc_id", null: false
    t.string "file_name", limit: 150, null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["kyc_doc_id"], name: "kyc_doc_id"
  end

  create_table "vendor_loading_stages_master", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "doc_type", limit: 100, null: false
    t.string "doc_name", limit: 100, null: false
    t.string "doc_key", limit: 100, null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "vendor_notifications_settings", charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.boolean "how_to_use_chat_email", default: true
    t.boolean "how_to_use_chat_push", default: true
    t.boolean "how_to_use_info_section_email", default: true
    t.boolean "how_to_use_info_section_push", default: true
    t.boolean "invitation_to_download_app_email", default: true
    t.boolean "invitation_to_download_app_sms", default: true
    t.boolean "post_an_offer_email", default: true
    t.boolean "post_an_offer_sms", default: true
    t.boolean "daily_price_notification_sms", default: true
    t.boolean "to_agree_to_tc_flow_email", default: true
    t.boolean "to_agree_to_tc_flow_sms", default: true
    t.boolean "to_complete_registration_email", default: true
    t.boolean "to_complete_registration_sms", default: true
    t.boolean "to_fill_kyc_and_bank_detail_email", default: true
    t.boolean "to_fill_kyc_and_bank_detail_sms", default: true
    t.boolean "update_app_notification_sms", default: true
    t.boolean "not_viewed_offers_notification_email", default: true
    t.boolean "not_viewed_offers_notification_sms", default: true
    t.boolean "not_viewed_offers_notification_push", default: true
    t.boolean "to_visit_app_email", default: true
    t.boolean "to_visit_app_sms", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "to_fill_kyc_and_bank_detail_push", default: true
    t.boolean "reminder_invitation_to_download_app_sms", default: true
    t.boolean "reminder_invitation_to_download_app_email", default: true
  end

  create_table "vendor_offer_activities", charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "offer_id"
    t.string "offer_type"
    t.boolean "posted_offer", default: false
    t.datetime "posted_offer_on"
    t.boolean "created_draft_offer", default: false
    t.datetime "created_draft_offer_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "vendor_port_approval", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "region_id", null: false
    t.integer "country_id", null: false
    t.string "port_name", null: false
    t.boolean "is_approve", default: false, null: false
    t.timestamp "created", default: -> { "CURRENT_TIMESTAMP" }, null: false
  end

  create_table "vendor_preferences", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "company_id", null: false
    t.integer "preference_id", null: false
    t.column "business_type", "enum('buy','sell')", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["company_id"], name: "company_id"
    t.index ["preference_id"], name: "preference_id"
    t.index ["user_id", "preference_id"], name: "user_id"
    t.index ["user_id"], name: "user_id_2"
  end

  create_table "vendor_preferences_port_temp", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "vendor_preference_id", null: false
    t.integer "port_id", null: false
    t.integer "priority_level", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["vendor_preference_id"], name: "vendor_preference_id"
  end

  create_table "vendor_preferences_ports", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "vendor_preference_id", null: false
    t.integer "port_id", null: false
    t.integer "priority_level", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["port_id"], name: "port_id_idx"
    t.index ["vendor_preference_id"], name: "vendor_preference_id_idx"
  end

  create_table "vendor_preferences_temp", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "company_id", null: false
    t.integer "preference_id"
    t.column "status", "enum('add','delete')", default: "add", null: false
    t.column "approval", "enum('pending','approve')", default: "pending", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["company_id"], name: "company_id"
    t.index ["preference_id"], name: "preference_id"
    t.index ["user_id"], name: "user_id"
  end

  create_table "vendor_region_country", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "region_id", null: false
    t.integer "country_ids", null: false
    t.integer "seller_id", null: false
    t.column "status", "enum('positive','negative','neutral')", default: "neutral", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["country_ids"], name: "country_ids"
    t.index ["region_id"], name: "region_id"
    t.index ["seller_id"], name: "seller_id"
  end

  create_table "vendor_requirement_activities", charset: "latin1", force: :cascade do |t|
    t.integer "user_id"
    t.integer "requirement_id"
    t.string "requirement_type"
    t.boolean "viewed_requirement", default: false
    t.datetime "viewed_requirement_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "vendor_sales_contract_files", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "purchase_contract_id", null: false
    t.string "file_name", limit: 100, null: false
    t.column "status", "enum('signed','unsigned')", null: false
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["purchase_contract_id"], name: "purchase_contract_id"
  end

  create_table "vendor_shippings", primary_key: "container_id", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "purchase_contract_id"
    t.integer "transaction_id"
    t.integer "invoice_id"
    t.date "load_by_date_planning"
    t.column "shipment_booking_done", "enum('yes','no')", default: "no"
    t.string "shipping_agent_name", limit: 100
    t.string "shipping_agent_companyname", limit: 100
    t.string "shipping_agent_address", limit: 100
    t.string "shipping_agent_city", limit: 20
    t.integer "shipping_agent_country"
    t.string "shipping_agent_mobile", limit: 20
    t.string "shipping_agent_phone", limit: 20
    t.string "shipping_agent_contact_email", limit: 50
    t.string "shipping_agent_office_email", limit: 50
    t.integer "shipping_line"
    t.string "other_shipping_line", limit: 50
    t.string "vessel_name", limit: 100
    t.string "voyage_number", limit: 100
    t.string "port_loading", limit: 30
    t.string "port_discharge", limit: 30
    t.string "port_final_destination", limit: 30
    t.date "cutoff_date"
    t.date "shipped_board_date"
    t.date "ETD"
    t.date "ETA"
    t.integer "shipping_schedule_reminder_count"
    t.string "container_numbers", limit: 30
    t.string "seal_number", limit: 30
    t.decimal "total_cargo_weight", precision: 6, scale: 3
    t.decimal "empty_container_weight", precision: 6, scale: 3
    t.decimal "net_cargo_weight", precision: 6, scale: 3
    t.string "bl_number", limit: 100
    t.date "bl_date"
    t.decimal "ocean_freight", precision: 5
    t.integer "loading_details_reminder_count"
    t.column "is_approved", "enum('pending','approved','rejected')", default: "pending", null: false
    t.string "comments", limit: 500
    t.string "container_series", limit: 10
    t.integer "copy_docs_reminder_count"
    t.string "container_steps_track", limit: 500
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "vendor_shippings_files", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "container_id"
    t.column "doc_type", "enum('1','2','3')", null: false
    t.string "load_stage", limit: 50
    t.string "file_name", limit: 100
    t.string "file_path", limit: 500
    t.column "is_approved", "enum('pending','approved','rejected')", default: "pending", null: false
    t.string "comments", limit: 500
    t.datetime "created", null: false
    t.datetime "modified", null: false
  end

  create_table "vendor_tell_afriend", primary_key: "seq_id", id: :integer, charset: "latin1", force: :cascade do |t|
    t.string "customer_name", limit: 45, null: false
    t.string "customer_company", limit: 45, null: false
    t.integer "customer_country_id", null: false
    t.string "customer_mobile_no", limit: 30, null: false
    t.string "customer_email", limit: 50, null: false
    t.integer "introducer_id", null: false
    t.integer "introducer_company_id", null: false
    t.integer "is_emailsent", limit: 1, null: false
    t.integer "is_onboarded", limit: 1, null: false
    t.integer "customer_company_id"
  end

  create_table "vendor_transaction_files", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "purchase_contract_id"
    t.integer "invoice_id"
    t.column "doc_type", "enum('sales','performa','actual')"
    t.string "file_name", limit: 100, null: false
    t.string "file_path", limit: 500, null: false
    t.column "status", "enum('signed','unsigned')", default: "unsigned", null: false
    t.column "is_approved", "enum('pending','reject','approved')", default: "pending", null: false
    t.string "comments", limit: 500
    t.datetime "created", null: false
    t.datetime "modified", null: false
    t.index ["purchase_contract_id"], name: "purchase_contract_id"
  end

  create_table "vendor_users_emails", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "email_id", null: false, unsigned: true
    t.boolean "is_bookmarked", default: false, null: false
    t.boolean "is_archived", default: false, null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["email_id"], name: "email_id"
    t.index ["user_id"], name: "user_id"
  end

  create_table "wishlists", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "preference_id", null: false
    t.integer "quantity"
    t.string "quantity_type", limit: 5
    t.integer "container_size_id"
    t.integer "container_count", null: false
    t.integer "packing_id"
    t.datetime "require_before_date"
    t.decimal "attachement_lower_limit", precision: 4, scale: 2
    t.decimal "attachement_upper_limit", precision: 4, scale: 2
    t.integer "port_id", null: false
    t.text "details", null: false
    t.integer "currency_id"
    t.column "price_type", "enum('range_price','range_lme','fixed_price','fixed_lme','open_price','open_lme')"
    t.float "lower_range"
    t.float "upper_range"
    t.float "fix_amount"
    t.integer "reoccerring_in_days", default: 0
    t.column "status", "enum('available','not_available','finding')", default: "finding"
    t.string "image", limit: 45, null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["container_size_id"], name: "container_size_id_idx"
    t.index ["currency_id"], name: "currency_id_idx"
    t.index ["packing_id"], name: "packing_id_idx"
    t.index ["port_id"], name: "port_id_idx"
    t.index ["preference_id"], name: "preference_id_idx"
    t.index ["user_id"], name: "user_id_idx"
  end

  create_table "wishlists_incoterms", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "wishlist_id", null: false
    t.integer "incoterm_id", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["incoterm_id"], name: "incoterm_id_idx"
    t.index ["wishlist_id"], name: "wishlist_id_idx"
  end

  create_table "wishlists_origins", id: :integer, charset: "latin1", force: :cascade do |t|
    t.integer "wishlist_id", null: false
    t.integer "origin_id", null: false
    t.datetime "created"
    t.datetime "modified"
    t.index ["origin_id"], name: "origin_id_idx"
    t.index ["wishlist_id"], name: "wishlist_id_idx"
  end

  add_foreign_key "bl_instruction_buyer", "bl_instructions_buyer_master", column: "bl_instruction_id", name: "bl_instruction_buyer_ibfk_2", on_update: :cascade, on_delete: :cascade
  add_foreign_key "bl_instruction_buyer", "companies", name: "ibl_instruction_buyer_ibfk_1", on_update: :cascade, on_delete: :cascade
  add_foreign_key "bl_instruction_buyer", "preferences", name: "bl_instruction_buyer_ibfk_3", on_update: :cascade, on_delete: :cascade
  add_foreign_key "preferences_composition", "preferences", column: "pref_id", name: "pref_id_fk"
end

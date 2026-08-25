// Package imports:
import 'package:get/get.dart';

enum SupportedLanguages { english, persian }

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    //English
    'en': {
      //app name
      'iran_exchange': 'IranExchange',

      //main screen
      'home': 'Home',
      'cryptos': 'Cryptos',
      'trade': 'Buy or Sell',
      'wallet': 'Wallet',
      'crypto_market': 'Crypto Market',

      //trade screen
      'please_select_type_cryptocurrency_purchase':
          'Please select the type of cryptocurrency purchase',
      'please_select_cryptocurrency_sell_type':
          'please select cryptocurrency sell type',
      'transaction_link_is_phrase_similar_address_info':
          "The transaction confirmation link is a phrase similar to the address but has more characters, which is the same phrase as TXID or HASH or Transaction id or Signature, which the sender's wallet displays to the person after transferring the cryptocurrency.",
      'message_sell_hint_maximum_time_to_register_a_cryptocurrency_sell':
          'In the direct sell method, the maximum time to register a cryptocurrency sell request is 30 minutes, and after transferring your cryptocurrency to the Iran Exchange address, you must immediately finalize the registration of your cryptocurrency sell request',
      'message_sell_hint_calculate_exact_amount':
          'The amount displayed on this page is approximate and the exact amount is calculated according to the type and number of cryptocurrencies and the exact time of transferring the cryptocurrency to the Iran Exchange wallet and will be visible in the transaction report section',
      'message_sell_hint_matching_the_type_of_cryptocurrency_and_the_selected_blockchain_network':
          'In the direct sells method, the selected cryptocurrency type and blockchain network must be the same as the user\'s asset cryptocurrency type and network',
      'message_sell_hint_introducing_crypto_man':
          'CryptoMan is an instant crypto (cryptocurrency) to Toman conversion system that grants users a dedicated address',
      'message_sell_hint_description_crypto_man':
          'As soon as you receive the cryptocurrency in your CryptoMan address, the system automatically registers a cryptocurrency sell order for you and transfers the amount to your bank account. You do not need to register a cryptocurrency sell order and withdraw Tomans',
      'message_sell_hint_crypto_man_minimum_and_maximum_amount_of_cryptocurrency':
          'Pay attention to the minimum and maximum amount of cryptocurrency you can send to your CryptoMan address',
      'your_in_network': 'Your in network',
      'memo_tag': 'Memo (tag or comment)',
      'memo_tag_hint':
          "The term tag or memo or comment is a phrase for a number of blockchain networks such as Ripple, TonCoin and Stellar, which is displayed in the receiver wallet and the sender must enter it when sending cryptos.",
      'send_to_personal_wallet': 'Send to my personal wallet',
      'keep_in_exchange_wallet': 'Keep in Iran Exchange Wallet',
      'your_asset_add_to_iran_exchange':
          'The cryptocurrencies will be added to your account on the exchange and you can sell or withdraw at any time.',
      'select_type_way': 'Select type way',
      'sell_from_iran_exchange_wallet': 'Sell from Iran Exchange wallet',
      'will_be_sold_crypto_currency':
          'The cryptocurrency in your Iran Exchange wallet will be sold and you do not need to send any cryptocurrency.',
      'crypto_send_to_your_wallet':
          'The crypto will be sent directly to the wallet address you enter.',
      'fast_sell_crypto_man': 'Fast sell (crypto man)',
      'personal_wallet_to_crypto_man_address':
          'Send cryptocurrency from your personal wallet to the Cryptoman address, then the system will convert your cryptocurrency to Toman and automatically deposit it into your bank account.',
      'deposit_to_iran_exchange': 'Deposit to Iran Exchange wallet',
      'desired_amount_will_deposited_to_iran_exchange_site':
          "If the deposit to Iran Exchange wallet check box is enabled, the desired amount will be deposited to the site's internal wallet, and if this option is disabled, the option to select a bank account to deposit Tomans is provided.",
      'direct_sell_and_submit_order': 'Direct sell and submit order',
      'use_your_wallet_txid':
          'Send cryptocurrency from your personal wallet to the Iran Exchange address and place a cryptocurrency sell order using the TXID in your wallet.',
      'use_crypto_man_need_a_verified_bank_card':
          'To use the Cryptoman system, basic authentication is required. Please first complete your authentication and register your bank card.',

      //errors
      'success': 'Success',
      'error': 'Error',
      'loading_order': 'Loading Order',
      'error_occurred': 'Error Occurred',
      'try_again': 'Try again',
      'no_result_found': 'No result found',
      'no_more_item_found': 'No more item found',
      'problem_in_getting_user_info': 'Problem in getting user information',
      'please_enter_text_message': 'Please enter the text of the message',
      'mission_accomplished': 'Mission accomplished',
      'bad_request_error': "bad request. try again later",
      'forbidden_error': "forbidden request. try again later",
      'unauthorized_error': "user unauthorized, try again later",
      'not_found_error': "url not found, try again later",
      'internal_server_error': "some thing went wrong, try again later",
      'unknown_error': "some thing went wrong, try again later",
      'timeout_error': "time out, try again late",
      'default_error': "some thing went wrong, try again later",
      'error_while_fetching_data': 'Error while fetching data',

      // user
      'login': 'Login',
      'mobile_number': 'Mobile number',
      'first_name': 'Name',
      'last_name': 'Family',
      'login_to_account': 'Login to your account',

      //validator
      'minimum_price': 'Minimum value is @minPrice @symbol',
      'maximum_price': 'Maximum value is @maxPrice @symbol',
      'maximum_decimal':
          'The number of decimal digits cannot exceed @maxDecimal',

      //crypto
      'best_crypto': 'Best Crypto',
      'best_seller': 'Best Seller',
      'newest': 'Newest',
      'favorites': 'Favorites',
      'dollar': '\$',
      'buy': 'Buy',
      'sell': 'Sell',
      'crypto_amount': 'Amount (@name)',
      'toman_equivalent': 'Equivalent (Toman)',
      'final_price': 'Final Price',
      'avg_final_price': 'Avg final price',
      'amount_should_between': '* Amount should between ',
      'until': 'until;',
      'be': 'be',
      'next_step': 'Next step',
      'choose_network': 'Choose network',
      'buy_from_iran_exchange': 'Buy @currency from iran exchange',
      'sell_to_iran_exchange': 'Sell @currency to iran exchange',
      'please_choose_network': 'Please choose the network',
      'amount_to': 'Amount to @currency',
      'amount_to_toman': 'Amount to toman',
      'payment_amount': 'Payment amount',
      'received_amount': 'Received amount',
      'more': 'More',
      'crypto_not_active': '@type @cryptoName crypto not active',
      'blockchain_network_transfer_fee': 'ٔNetwork transfer fee',
      'wage': 'Wage',
      'you_have_balance_lack':
          'You have a balance shortage of @balance Tomans.',

      //profile
      'account': 'Account',
      'saved_wallets': 'Saved wallets',
      'account_information': 'Account information',
      'discounts_and_rewards': 'Discounts and rewards',
      'introducing_friends': 'Introducing Friends',
      'support': 'Support',
      'privacy_policy': 'Privacy policy',
      'logout': 'Exit from the user account',
      'toman': 'toman',
      'authorization': 'Authorization',
      'wallet_balance': 'Wallet balance',
      'no_bookmarks_found': 'No bookmarks found',
      'bank_cards': 'Bank Cards',
      'failed_operation': 'The operation failed',
      'exchange_report': 'Exchange Report',
      'transactions': 'Transactions',
      'transactions_report': 'Transactions report',
      'reports': 'Reports',
      'account_security': 'Account security',

      // Profile security
      'security_login': 'Login security',
      'login_with_two_factor_authentication_activated':
          'Google Authenticator sign-in is enabled for you. From now on, you will need to enter the verification code you receive through the Authenticator app to log in to your account',
      'by': ' by ',
      'inactive': ' inactive ',
      'active': 'active',
      'otp_description':
          ' this option, a verification code will be sent to @mobile number when you log in to your account. ',
      'for': 'For',
      'deactivation': ' Deactivation, ',
      'totp_from_application': ' Verification code via app ',
      'authenticator': ' Authenticator ',
      'enter_what_you_receive_in_this_field':
          ' enter you receive in this field ',
      'request_deactivation': 'Request deactivation',
      'login_security_settings': 'Login security settings',
      'two_factor_authentication_step_one':
          'Installing the Authenticator application (google authenticator, microsoft authenticator)',
      'two_factor_authentication_step_two':
          'Scan the QR code or enter the code in the authenticator application',
      'two_factor_authentication_step_three':
          'Enter the 6-digit verification code in the box below and send it.',
      'login_with_two_factor_authentication':
          'Login with two-factor authentication',
      'wallet_withdrawal_security_verification_code_text':
          'Enter the confirmation code sent via SMS to mobile number @mobile in this field.',
      'login_security_description':
          'By enabling this option, you will receive a verification code from your Authenticator app when you log in to your account. Enter this code in IraniCard to log in to your account',

      //FAQ
      'category_of_questions': 'Category of questions',
      'training_and_guidance': 'Training and guidance',
      'no_question_found': 'No question Found',

      //received factors
      'received_factors': 'Received Factors',
      'factors': 'Factors',
      'no_received_factor_found': 'There is no received invoice',
      'no_more_received_factor': 'No more received factor found',
      'invoice_details': 'Invoice details',
      'payment_code': 'Payment code',
      'the_part': 'Part',
      'exchange_price': 'Exchange price',
      'product_price': 'Product amount',
      'total_amount': 'Total amount',
      'payment_deadline': 'Payment deadline',
      'description': 'Description',
      'pay_received_factor': 'Pay factor',

      //security
      'close': 'Close',
      'verification_code': 'verification code',
      'or': 'or',
      'understand': 'understand',
      'enter_wallet_otp': 'Please enter the code sent to @mobile number',
      'enter_verification_code': 'Enter verification code',
      'did_not_received_code': "Didn't get the code?",
      'please_wait_for_processing_wallet_balance':
          'The system is processing your wallet balance.\n please wait',

      //payments
      'payments': 'Payments',
      'amount': 'Amount',
      'verify_date': 'verify date',
      'settlement_date': 'deposit date',
      'request_date': 'request date',
      'more_details': 'More Details',
      'no_payment_found': 'No payment found',
      'no_more_payment_found': 'No more payment found',
      'payment_details': 'Payment details',
      'title': 'Title',

      //orders
      'order_details': 'Order details',
      'no_order_found': 'No order found',
      'no_more_order_found': 'No more order found',
      'cancel_order': 'Cancel order',
      'order_refunded_successfully': 'Order refunded successfully',

      //wallet profile
      'still_dont_add_wallet':
          'You have not added a cryptocurrency wallet yet.',
      'crypto_wallet_name_desc':
          'Example: My personal wallet, Mohammad wallet.',
      'sure_you_want_to_delete_wallet':
          'Are you sure to delete the selected wallet?',
      'delete_wallet': 'Delete wallet',

      //market
      'search_among_crypto': 'Search among 2000 cryptos',
      'default': 'Default',
      'highest_price': 'Highest price',
      'lowest_price': 'Lowest price',

      // Survey
      'survey': 'Survey',
      'add_your_desired_crypto': 'Add your desired cryptocurrency',
      'if_crypto_currency_you_want_not_in_list':
          'Dear user, if the crypto currency you want is not in the list below, register it through the request form to add a crypto currency.',

      //support
      'choose_your_support_method': 'Choose your support method',
      'online_chat_with_support': 'Online chat with support',
      'message_to_support': 'Message to support',
      'faq': 'FAQ',
      'contact_support': 'Contact support',
      'message_subject': 'Message subject',
      'message_title': 'Message title',
      'message_content': 'Message content',
      'order_number': 'Order number',
      'order': 'order',
      'new_message_to_support': 'New message to support',
      'attach_file': 'File attachment',
      'up_to_three_picture_and_maximum_is_one_mg':
          'Up to 3 Jpeg or PNG images, maximum 1 MB',

      //tickets
      'tickets': 'Tickets',
      'ticket_details': 'Ticket details',
      'new_ticket': 'New Ticket',
      'create_ticket': 'Create Ticket',
      'no_ticket_found': 'No Ticket Found',
      'no_more_ticket_found': 'No more ticket found',
      'iranicard': 'Iranicard',
      'downloaded_successfully': 'Downloaded successfully',
      'download_failed': 'Download failed',
      'please_first_insert_message': 'Please insert message first',
      'close_ticket': 'Close ticket',
      'max_image_count': 'You can send up to 3 photos',
      'is_close_ticket': 'This ticket is closed',
      'write_message': 'Write your message...',
      'error_loading_order': 'Error loading order',
      'new_message_count': '@newMessageCount new messages',

      //change server
      'change_server_address': 'Change server address',

      //Authorization Custom alerts
      'notification': 'notification',
      'add_bank_card_need_auth':
          'You need level one authorization to add a bank card',
      'go_to_auth': 'Go to Authorization screen',
      'fill_autho_alert_desc':
          'By confirming your identity, you can increase the security of your account and without limitations on the trade.',

      // Authorization
      'authorized': 'Authorized',
      'upgrade_user_authorization': 'Upgrade User Authorization',
      'send_otp': 'send code',
      'otp_code_should_contains_six_number': 'OTP code should be 6 digits',
      'select_date': 'Select Date',
      'choose': 'Choose',
      'to_deposit_please_complete_your_authentication':
          'To deposit into your wallet, please first complete your authentication process.',
      'complete_authorization': 'Complete authorization',
      'birth_date': 'Birth date',
      'cant_be_empty': 'ّField can not be empty',
      'national_code': 'National code',
      'max_size_file_error': 'The maximum size of the media is @size MB',
      'email': 'Email',

      'yes': 'Yes',
      'refuse': 'Cancel',

      //wallet
      'total_value_of_my_wallets': 'Total value of my wallets',
      'deposit': 'Deposit',
      'withdraw': 'Withdraw',
      'my_wallets': 'My wallets',
      'just_with_value': 'Just with value',
      'wallet_details': 'Wallet details',
      'destination_address': 'Destination address',
      'destination_wallet_address': 'Destination Wallet Address',
      'not_found_wallet':
          'Unfortunately, no wallet was found matching the cryptocurrency @wallet and the network @network',
      'select_wallet': 'Select wallet',
      'add_new_crypto_wallet': 'Add new wallet',
      'enter_crypto_wallet_name': ' Enter wallet name',
      'enter_wallet_address': 'Enter wallet address',
      'crypto_wallet_address_not_valid': 'Wallet address not valid',
      'crypto_wallet_memo_not_valid': 'Wallet memo not valid',
      'add_wallet': 'Add Wallet',
      'save_crypto_wallet': 'Save Wallet',
      'custom_title': 'Custom title',
      'wallet_title_will_show_with_this_name':
          'Your wallet will be shown to you with this name',
      'wallet_address': 'Wallet address',
      'crypto_wallet_address_desc':
          'This address must belong to the @name network.',
      'wallet_tag': 'Memo, tag or comment',
      'entry_wallet_network':
          'Enter the wallet corresponding to the currency @name and the network @network',
      'choose_your_deposit_type': 'Choose your deposit type.',
      'toman_deposit': 'Toman deposit',
      'cryptocurrency_deposit': 'Cryptocurrency Deposit',
      'content_copied': 'Content Copied',
      'not_add_bank_card_yet': 'You have not added a bank card yet',
      'bank_account_information': 'Bank cards',
      'rejected_due_to': 'Rejected due to: @reason.',
      'tag_or_memo_in_network':
          'Tag address, memo or network in network @network',
      'memo_tag_caution':
          'Please make sure your memo, tag or network is correct; Otherwise, the currency will not be deposited into the IranCard account and settlement is not possible.',
      'up_to_price_by_toman': 'up to @price toman',
      'deposit_to_wallet': "deposit to wallet",
      'transfer_network': 'Wallet Transfer',
      'deposit_address': 'deposit address',
      'crypto_has_memo_tag':
          'Your selected currency has a memo (tag or comment). Please make sure the code is correct when depositing @name.\nOtherwise, your funds will be lost.',
      'understand_memo_tag_necessity':
          'I understand the need for memos (tags or comments).',
      'accept_and_continue': 'Accept and Continue',
      'choose_your_withdraw_type': 'Choose your withdrawal type.',
      'toman_withdraw': 'Toman Withdraw',
      'cryptocurrency_withdraw': 'Crypto Withdraw',
      'withdrawal_price': 'Withdrawal price',
      'settlement_request': 'Settlement request',
      'withdraw_from_the_wallet': 'Withdraw from the wallet',
      'deactivated': 'Deactivated',
      'retrieve_from_wallet': 'retrieve from wallet',

      // wallet charge
      'deposit_amount': 'deposit amount',
      'pay': 'Pay',
      'deposit_with_charge_id': 'Charge with deposit ID',
      'choose_gateway': 'choose gateway',
      'more_than_gateway_limit_alert':
          "Due to the limitations of the port, charging more than @limit million tomans is done by going to the bank and using the payment ID.",
      'minimum_amount_charge':
          'The minimum amount to charge the wallet must be @minimum Tomans',
      'maximum_amount_charge_gateway':
          'The maximum amount for charging the wallet must be @maximum Tomans',
      'just_enter_numeric_value': 'Please just enter a numeric value',
      'select_the_card_number': 'Select the card number',
      'has_no_verified_card': 'You have no verified bank card',
      'add_bank_card': 'Add card',
      'add_new_card': 'Add new bank card',
      'save_new_bank_card': 'Save bank card',
      'edit_card': 'Bank card editing',
      'paste': 'Paste',
      'card_number': 'Card Number',
      'sheba_number': 'Sheba',
      'enter_your_bank_card_number': 'Enter your bank card number',
      'please_select_card_number': 'Please select a card number',
      'bank_card_account_holder':
          'The card number must be in the name of the account holder.',
      'redirecting': 'Redirecting ...',
      'please_wait': 'Please wait',
      'return_to_wallet': 'return to wallet',
      'wallet_charge_success': 'Payment successful',
      'wallet_charge_fail': 'Payment failed',
      'wallet_charge_success_desc':
          'The amount paid will be charged in your wallet in a moments',
      'wallet_charge_waiting_desc':
          'The system is checking your payment status',
      'wallet_charge_fail_desc': 'Unfortunately, your wallet failed to charge',
      'purchase_gateway': 'Internet payment gateway @gatewayName',
      'payment_status': 'Payment Status',
      'edit': 'Edit',
      'select_as_default': 'Select as default',
      'sheba_number_must_be_24': 'Sheba number must be 24 characters',

      // wallet deposit with id
      'please_insert_amount': 'Please insert amount',
      'charge_with_id': 'Charge with ID',
      'charge_without_id': 'Charge without ID',
      'receive_id_of_the_deposit': 'Receive deposit ID',
      'current_balance': 'current balance',
      'done_with_automatic_confirmation':
          'This type of charging is done with automatic confirmation.',

      // wallet deposit with id details
      'this_amount_should_be_through': 'This amount should be through ',
      'satna_paya': 'satna or paya',
      'deposited_into_the_account_of_paliz':
          'To be deposited to the account of Paliz Thinkers Company with the following details.',
      'after_deposit_your_wallet_automatically_charged':
          'After Wise, your wallet will be automatically charged to the collection account with the following ID.',
      'source_account_information': 'Source account information',
      'source_account_number': 'source account number',
      'bank': 'Bank',
      'destination_account_information': 'Destination Account Information',
      'name_of_the_account_holder': 'Name of the account holder',
      'paliz_inc': 'Paliz Company',
      'deposit_id': 'Deposit ID',
      'account_number': 'Account number',
      'careful_in_entering_the_amount_and_payment_id':
          'Be careful in entering the amount and payment ID; In case of discrepancy, the money will not be deposited into the Irancard account and will be returned to your account by the bank.',
      'shortage_wallet_balance_description':
          'Unfortunately, your balance is insufficient. You have a balance shortfall of @shortageWalletBalance Tomans.',

      //wallet charge without id
      'fill_all_added_deposit_proof':
          'Fill in all the fields of the available deposit documents',
      'send_documents': 'Send proof image',
      'trace_id_not_empty': 'Trace field cannot be empty.',
      'choose_image_desc': 'Choose your image',
      'proof_of_deposit': 'proof of deposit',
      'enter_trace_code': 'Enter your deposit tracking code',
      'choose_image': 'choose image',
      'upload_deposit_receipt': 'Upload deposit receipt',
      'add_new_image': 'Add new image',
      'total_deposit_amount': 'Total deposit amount',

      // custom login section
      'please_login_to_view_wallets':
          'Please login to your account to view your wallets.',
      'please_login_to_view_bookmarks':
          'Please login to your account to view your bookmarks.',

      //fast access
      'portfolio': 'Portfolio',
      'orders': 'Orders',
      'security': 'Security',
      'history': 'History',

      //home portfo
      'see_all': 'See all',
      'be_currency': 'be @currency',
      'total_value_of_your_portfolio': 'Total value of your portfolio',

      //wallet transaction
      'wallet_transactions': 'Wallet transactions',
      'wallet_transaction_balance': 'موجودی کیف پول @currency',
      'wallet_currency': '@currency wallet',
      'no_more_transactions': 'No more transactions',
      'wallet_charge': 'Wallet Charge',
      'wallet_charge_display_id': 'tracking code',
      'confirm_and_pay': 'confirmation and payment',
      'buy_from_iranicard': 'Buy from Iran Exchange',
      'sell_to_iranicard': 'Sell to Iran Exchange',
      'details': 'Details',
      'no_transaction_found':
          'No transactions have been recorded for you.\nTo charge your @currency wallet, please select the "Deposit" button.',
      'value': 'Value',

      //wallet transaction status
      'cancel': 'Cancel',
      'pending': 'Pending',
      'waiting_to_pay': 'Waiting to pay',
      'unsuccessful': 'Unsuccessful',
      'payed': 'Payed',
      'settlement': 'settled',
      'unknown': 'Unknown',
      'fail': 'Fail',
      'expired_score': 'Expired Score',
      'withdraw_pending': 'Withdraw pending',
      'deposit_pending': 'Deposit pending',
      'sell_to_iranicard_pending': 'Sell pending',
      'buy_from_iranicard_pending': 'Buy pending',
      'sell_pending': 'Sell pending',
      'buy_pending': 'Buy pending',
      'swap_withdraw_pending': 'Withdraw Pending',
      'swap_withdraw': 'Swap Withdrawal',
      'swap_deposit': 'Swap Deposit',
      'swap_deposit_pending': 'Deposit Pending',
      'wallet_charge_pending': 'Charge wallet pending',

      //ticket status
      'expert_to_user': 'Expert to user',
      'doing': 'Doing',
      'closed': 'Closed',
      'answered': 'Answered',
      'waiting': 'Waiting',
      'not_seen': 'Not Seen',

      //payment status
      'cash_out_processing': 'Cash Processing',
      'failed_settlement': 'Failed Settlement',
      'verify': 'verified',
      'deleted': 'deleted',

      //order status
      'needs_docs_verification': 'Needs documents verification',
      'in_progress': 'Under review',
      'forty_hour_consideration': '72-hour review',
      'canceled': 'Canceled',
      'payment_is_not_confirmed': 'Payment is not confirmed',
      'returned': 'Money has been refunded to the user',
      'finished': 'Done',
      'waiting_to_pay_complete': 'Waiting for order payment to be completed',
      'processing': 'Processing',

      //bank cards status
      'rejected': 'Rejected',

      //wallet withdraw
      'withdraw_currency': 'Withdraw @currency',
      'choose_cryptocurrency': 'Choose Cryptocurrency',
      'withdrawal_network': 'Withdraw network',
      'all_stock': 'All stock',
      'withdrawal_amount': 'Withdrawal amount',
      'min_max_withdrawal_amount':
          'Minimum withdrawal amount @min and maximum withdrawal amount @max',
      'this_address_belongs_to_network':
          'This address belongs to the @network.',
      'withdrawal_rate': 'Withdrawal rate',
      'withdrawal_network_fee': 'Withdrawal network fee',
      'scan_wallet': 'Scan wallet',
      'search_in_wallets': 'Search in wallets',
      'no_wallet_with_this_name_found': 'No wallet with this name found',
      'zero_balance_error': 'Your balance is zero.',
      'please_select_desired_currency': 'Please select the desired currency',
      'please_enter_withdrawal_amount': 'Please enter withdrawal amount',
      'please_select_wallet_address': 'Please select wallet address',
      'please_enter_memo_tag': 'Please enter memo/tag/comment',
      'currency_must_be_greater_than_min_value':
          'Selected currency value must be greater than @minValue @name',
      'wallet_balance_smaller_than_selected_amount':
          'Selected amount plus withdraw network amount smaller than your @name wallet balance',
      'i_dont_have_memo':
          'I confirm that entering a memo/tag/comment is not necessary.',
      'input_memo_tag_is_required':
          'It is required to enter a memo/tag/comment or accept that it is not necessary.',

      // Withdraw hint
      'enter_amount_you_want_to_withdraw':
          'Enter the amount you want to withdraw.',
      'select_destination_account':
          'Select the destination account (the bank card or Sheba number must already be registered and verified in your account).',
      'submit_settlement_request': 'Submit a settlement request.',
      'withdrawal_amount_will_deposited':
          'The withdrawal amount will be deposited into the selected account within banking cycles. The deposit time may vary depending on the banking payment network.',
      'if_you_need_to_follow_up':
          'If you need to follow up, you can check the withdrawal status from the Toman Wallet Transactions section.',
      'select_your_desired_crypto':
          'Select your desired crypto and transfer network for withdrawal.',
      'enter_withdrawal_amount': 'Enter the withdrawal amount.',
      'enter_destination_wallet_address':
          'Enter the destination wallet address.',
      'if_cryptocurrency_requires_memo_tag':
          'If the selected cryptocurrency requires a <b>memo, tag, or comment</b>, be sure to enter it as well.',
      'make_sure_destination_wallet_match':
          'Make sure the destination wallet address matches the selected transmission network.',
      'in_addition_be_sure_address_entered':
          'In addition to the address, be sure to enter a memo, tag, or comment <b>(Comment/ Memo/ Tag)<b/>. Otherwise, it will be lost.',

      // Deposit hint
      'cryptocurrency_wallet_recharge': 'Cryptocurrency wallet recharge',
      'select_your_desired_encryption':
          'Select your desired encryption and transmission network.',
      'destination_wallet_will_displayed':
          'The destination wallet address (IranExchange) will be displayed to you. Please copy it.',
      'transfer_wallet_will_displayed':
          'Transfer the desired amount to the displayed address via your cryptocurrency wallet or exchange.',
      'your_wallet_automatically_charged':
          'Your wallet will be automatically charged after the transaction is confirmed on the network.',
      'deposit_other_crypto_currencies_to_address':
          'Depositing other cryptocurrencies to this address may result in the loss of your funds.',

      //barcode
      'barcode_not_found': 'Barcode not found',
      'no_image_selected': 'No image selected',

      //trade alert
      'please_enter_desired_toman_amount':
          'Please enter the desired Toman amount',
      'please_enter_currency_amount':
          'Please enter the desired @currency amount',

      //invoice
      'free': 'Free',
      'transmission_network': 'Transmission network',
      'transfer_fee': 'Transfer fee',
      'invoice': 'Invoice',
      'failed_purchase': 'Failed Purchase',
      'please_retry_purchase': 'Please register the order again.',
      'return': 'return',
      'factor_number': 'Factor Number',
      'manual_factor_payment': 'Manual Factor Payment',
      'warnings': 'Warnings',
      'guidelines': 'Guidelines',
      'by_fata_police_cryptocurrency_purchase_may_hold':
          "By order of the Honorable FATA Police, users' cryptocurrency purchase orders may be placed on hold for 72 hours.",
      'completing_authentication_required':
          'Completing authentication is required to place an order.',
      'careful_when_choosing_transfer_network':
          'Please be careful when choosing the transfer network when making a direct withdrawal. The selected network needs to be exactly the same as the receiving wallet network.',
      'be_sure_enter_memo_if_needed':
          'If the destination wallet address has a memo, be sure to enter the memo; otherwise, there is no need to enter the memo in the corresponding field.',
      'avoid_registering_timed_wallet_address':
          'Avoid registering a timed wallet address due to the possibility of time-consuming transactions.',
      'be_sure_to_rear_order_details':
          'Be sure to read the order details and ensure the accuracy of the information before making payment.',
      'to_receive_transaction_hash_refer_to_order':
          'To receive the transaction hash, you can refer to the order tracking section after changing the order status to completed.',
      'exchange_fee_get_by_blockchain':
          'The exchange fee is charged by the blockchain network and Iran Exchange is not a beneficiary',
      'iran_exchanges_fee_depending_on_cryptocurrencies':
          "Iran Exchange's fees vary depending on the number of cryptocurrencies being exchanged; you can view the exact fee ranges in the Terms and Conditions section.",
      'type_and_quantity': 'Type and quantity',
      'rate_crypto': 'Rate @crypto (1x)',
      'currency_rate': 'Rate @crypto',
      'interchange_wage': 'Interchange wage',
      'bank_wage': 'Bank wage',
      'bank_payable_amount': 'Bank payable amount',
      'wallet_payable_amount': 'Wallet payable amount',
      'use_wallet_balance': 'Use Wallet Balance',
      'balance': 'Balance',
      'official_invoice': 'Official Invoice',
      'official_invoice_tooltip_description':
          'According to the law on the system of taxpayers in cryptocurrency purchase orders, because these orders are considered currency conversion orders, an official invoice will be issued only for the fee and VAT amount, and the equivalent of 10% of Iran Exchange\'s fee will be added to your invoice',
      'vat': 'Tax',
      'factor': 'factor',
      'discount_code': 'Discount code',
      'remove': 'remove',
      'apply': 'apply',

      //invoice sell
      'confirm_transaction_link': 'Transaction Confirmation Link',
      'transaction_link_cannot_be_empty': 'Transaction list can not me empty',
      'buy_crypto_with_high_value':
          'To buy crypto with an amount above @value million Tomans, you must top up your Toman wallet and then purchase crypto.',
      'does_not_have_enough_crypto_in_wallet':
          'Unfortunately, you do not have enough crypto in your wallet to sell. Please increase your @crypto wallet balance.',
      'increase_balance': 'Increase balance',

      //term and condition
      'iran_exchange_terms_and_conditions':
          'Terms and conditions of IranExchange',
      'no_terms_and_conditions_found': 'No terms and conditions found',

      //referral
      'create_referral_code_desc':
          'By creating an invitation code, you can invite your friends to IranExchange and share in the profits of their purchases from IranExchange.',
      'user': 'User',
      'earn_money_from_iranexchange': 'Earn money from IranExchange',
      'create_referral_code': 'Create Referral Code',
      'wait_for_settle_price_desc':
          '@waitForSettlePrice Toman is under review for settlement and will be credited to your account after confirmation.',
      'withdrawable_income': 'withdrawable income',
      'withdraw_request': 'withdrawal request',
      'your_referral_code': 'Your Referral Code',
      'sum_of_invited': 'Number of invited',
      'sum_of_income': 'Sum of income',
      'depositiable': 'Depositable',
      'incomes': 'Incomes',
      'no_referral_income_found': 'No referral income found',
      'no_more_referral_income_found': 'No more referral income',
      'people': 'People',
      'invited': 'Invited',
      'no_referral_user_found': 'No invited user found',
      'no_more_referral_user_found': 'No more invited user found',

      //referral status
      'waiting_for_settlement': 'Waiting for settlement',
      'use_score': 'Use score',
      'get_score': 'Get score',
      'not_settlement': 'Not settlement',

      //wallet info modal
      'digital_currency_deposit': 'Steps to deposit digital currency',
      'choose_password_amount_network_step':
          'First, choose your preferred currency, number and transfer network.',
      'copy_wallet_address_step':
          'Copy or scan the displayed Volt address and send the desired amount of cryptocurrency to it in the selected network.',
      'copy_transaction_code_after_transfer_step':
          'After transferring the cryptocurrency, copy the transaction confirmation code from the transaction details at the source of the transfer and add it in the transaction confirmation link box below.',

      //update related
      'update': 'Update',
      'upToDate': 'Up to date',
      'updateAvailable': 'Update available',
      'mashe': 'Force Update',
      'preMashe': 'Deprecate Soon',
      'app': 'Application ',
      'new_version': 'New Version of',
      'update_available': ' update available!',
      'released': 'application has been released!',
      'new_version_changes': 'New version changes:',
      'last_version': 'The latest version of ',
      'has_been_installed': 'has been installed',
      'version_changes': 'Changes in this version',
      'remind_me_later': 'Remind me later',

      //recent completed order
      'your_order': 'Your order',
      'in_date': 'in date ',
      'done_successfully': ' done successfully.',
      'increase_satisfaction_desc':
          'By improving which of the following items, we can increase your satisfaction with Iranicard services?',
      'submit_score': 'Submit score',
      'score_later': 'score later',
      'inappropriate_expert_response': 'inappropriate expert response',
      'delay_in_providing_services': 'delay in providing services',
      'defects_in_the_process_of_purchasing_or_receiving_services':
          'Defects in the process of purchasing or receiving services',
      'not_solving_the_problem_or_solving_the_problem':
          'Not solving the problem or solving the problem',
      'the_complexity_and_difficulty_of_working_with_the_application':
          'The complexity and difficulty of working with the application',
      'the_inappropriateness_of_the_final_price':
          'The inappropriateness of the final price',
      'respectful_behavior_of_the_expert':
          'More respectful behavior of the expert',
      'faster_handling_of_problems': 'faster handling of problems',
      'speed_and_quality_in_providing_services':
          'Speed and quality in providing services',
      'providing_better_advice_and_guidance':
          'Providing better advice and guidance',
      'improving_the_buying_process': 'improving the buying process',
      'more_reasonable_price': 'more reasonable price',
      'effective_and_friendly_expert_communication':
          'Effective and friendly expert communication',
      'speed_of_action_in_providing_services':
          'speed of action in providing services',
      'providing_sufficient_and_clear_information':
          'Providing sufficient and transparent information',
      'attractive_discounts_and_offers': 'attractive discounts and offers',
      'simplicity_and_ease_of_working_with_the_application':
          'Simplicity and ease of working with the application',
      'appropriateness_of_the_final_price':
          'appropriateness of the final price',
      'rate_your_buy_experience':
          'How would you rate your shopping experience?',
      'other_reasons': 'Other reasons',

      //DataTime
      'hour': 'Hour',

      //factor
      'manual_factor': 'Manual factor',
      'deposit_to_account': 'Deposit to account',
      'total_cost': 'Total cost',
      'gateway': 'Payment through the portal',

      //order details
      'status': 'Status',
      'observe': 'Observe',
      'attachments': 'Attachments',
      'score_of_this_order': 'Score of this order',
      'order_date': 'Order date',
      'symbol': 'Symbol',
      'your_wallet_address': 'Your wallet address',
      'transaction_id': 'Transaction ID',
      'price': 'Price',
      'order_amount': 'order amount',
      'product_price_at_the_time_of_order':
          'Cryptocurrency price at the time of order',
      'currency_price_at_the_time_of_order':
          'Currency price at the time of order',
      'custodial': 'Custodial',
      'discount': 'Discount',
      'order_payment': 'order payment',
      'order_type': 'Order Type',

      //stock
      'notify_me_when_activated': 'Notify me when activated',
      'dont_inform_me_anymore': "You don't need to inform anymore",
      'notify_you_asap_product_available':
          'We will notify you as soon as the product is available.',
      'product_availability_notif_disabled':
          'Product availability notification has been disabled for you.',

      //under development
      'under_development': 'Under Development',

      //page not found
      'page_not_found':
          'Unfortunately, the page you\'re looking for can\'t be found.\nPlease try again.',

      //permission
      'access': 'Access',
      'access_notification_permission':
          'Be the first to know about all important announcements, discounts, and festivals by enabling notifications.',
      'allow': 'Allow',

      //intro
      'intro': 'Introduction',
      'next': 'Next',
      'previous': 'Previous',
      'welcome_to_iranicard_s_specialized_crypto':
          'Welcome to IranCards specialized cryptocurrency exchange!',
      'buy_and_sell_more_than_five_thousand_crypto':
          'Buy and sell more than 2000 cryptocurrencies on Iran Exchange',
      'trade_more_than_five_thousand_crypto':
          'Trade more than 2000 different cryptocurrencies on Iran Exchange',
      'with_keeping_and_selling_capability':
          'With the ability to buy, keep and sell cryptocurrencies',
      'iran_exchange_start_of_investing_journey':
          'IranExchange, a start to the investment journey',
      'fast_easy_trading':
          'Make transactions easily, in the shortest possible time',

      //crypto man
      'crypto_man': 'Crypto man',
      'crypto_man_alert_description':
          'Dear user, if your sale through CryptoMan is not completed automatically, please only contact support experts and strictly avoid registering the transaction confirmation link manually.',

      //no internet (need translation for when come from iranicard)
      'no_internet': 'No Internet Connection',
      'no_internet_desc': 'Please check your internet connection.',
      'wifi_setting': 'Wi-Fi',
      'cellular_setting': 'Cellular',
      'go_to_setting_for_network_connection':
          'Go to Your Settings for Network Connection',
      'retry': 'ًRetry',

      // Swap
      'swap': 'Swap',
      'swap_title': 'Swap',
      'from': 'From',
      'to': 'To',
      'available_balance': 'Available balance',
      'exchange_rate': 'Exchange rate',
      'converting': 'Swapping...',
      'entered_amount_less_than_allowed':
          'The entered value is less than the allowed value.',
      'swap_confirm': 'Confirm swap',
      'pay_method': 'Payment method',
      'rate_fee': 'Conversion Fee',
      'second': 'second',
      'updating_price': 'Updating price ...',
      'price_will_be_updated_every_other_seconds':
          'Price will be updated every @time seconds',
      'swap_min_max_value':
          'Minimum swap amount @min_amount and \nmaximum @max_amount @fa_name',
      'swap_min_amount_error': ' Minimum swap amount @min_amount @fa_name.',
      'swap_max_amount_error': 'Maximum swap amount @max_amount @fa_name.',
      'do_not_have_enough_balance_for_swap':
          'Unfortunately, your balance is not sufficient for the swap. Please increase the balance of your @crypto wallet.',

      // Swap statue
      'progress': 'Progress',

      // Swap history
      'swap_history': 'Swap history',
      'swap_volume': 'Swap volume',
      'swap_rate': 'Swap rate',
      'swap_details': 'Swap details',
      'last_swaps_transactions': '5 last swaps transactions',
      'swap_date': 'Swap Date',
      'swap_fee': 'Swap Fee',
      'payment_method': 'Payment Method',
      'swap_request_result_detail':
          'Details of this request can be viewed in your transaction history.',
      'Your_swap_request_is_being_reviewed':
          'Your exchange was completed successfully.',

      // Discount crypto
      'discount_crypto': 'Discount crypto',
      'discount_tether': 'Tether with discount',
      'buy_crypto_with_discount': 'Buy @crypto with discount',
      'best_price': 'Best price',
      'fixed_and_unlimited_rate':
          '<b>Fixed and unlimited rate:</b> On OTC exchanges where the rate is offered in a fixed and unlimited manner, all users can request the minimum and maximum allowed order placement amount at this rate, and no rate increase will occur with increasing order volume.',
      'variable_and_capped_rate':
          '<b>Variable and capped rate:</b> On P2P exchanges where rates are offered in a variable and capped manner, the displayed rate is equal to the minimum amount allowed for placing an order, and as the order volume increases, the final rate will also increase.',
      'ease_of_purchase':
          '<b>Ease of purchase:</b> In easy purchase mode, the user has the option of paying directly through the bank portal, but in the other mode, he is required to top up his account via bank deposit.',
      'price_in_other_exchange': 'Price in other exchang',
      'wallex': 'Wallex',
      'nobitex': 'Nobitext',
      'ramzinex': 'Ramzinex',
      'tether_land': 'Tether land',
      'aban_tether': 'Aban tether',
      'this_service_not_available': 'This service not available.',
      'buy_until_time': 'Buy until @time',
      'if_unsuccessful_please_try_again':
          'If payment is unsuccessful, please try again in 30 minutes.',

      //user session
      'no_session_found': 'No session history found',
      'no_more_session_found': 'No more session history found',
      'login_history': 'Login history',
      'active_devices': 'Active devices',
      'terminate_session': 'Terminate session',
      'are_you_sure_to_terminate_session':
          'Are you sure you want to terminate this session?',
      //tether gold
      'tether_gold': 'Tether Gold',
      '18_karat_gold': '18-karat gold',
      'grams': 'Grams',
      'amount_to_gram': 'Amount to gram',
      'price_of_1_gram_of_18_karat_gold': 'Price of 1 gram of 18 karat gold',
    },
    //Persian
    'fa': {
      //app name
      'iran_exchange': 'ایران اکسچنج',

      //main screen
      'home': 'خانه',
      'cryptos': 'رمزارزها',
      'trade': 'خرید و فروش',
      'wallet': 'کیف پول',
      'crypto_market': 'بازار رمزارز',

      //trade screen
      'please_select_type_cryptocurrency_purchase':
          'لطفا روش خرید رمزارز را انتخاب کنید',
      'please_select_cryptocurrency_sell_type':
          'لطفا روش فروش رمزارز را انتخاب کنید',
      'transaction_link_is_phrase_similar_address_info':
          'لینک تایید تراکنش عبارتی شبیه به ادرس است ولی دارای تعداد کاراکترهای بیشتر که همان عبارت TXID یا HASH یا Transaction id یا Signature است که کیف پول ارسال کننده، پس انتقال رمزارز، آن را به شخص نمایش می دهد',
      'message_sell_hint_maximum_time_to_register_a_cryptocurrency_sell':
          'در روش فروش مستقیم، ماکسیمم زمان ثبت درخواست فروش رمزارز ۳۰ دقیقه است و پس از انتقال رمزارز خود به ادرس ایران اکسچنج باید بلافاصله ثبت درخواست فروش رمزارز خود را نهایی کنید',
      'message_sell_hint_calculate_exact_amount':
          'مبلغ نمایش داده شده در این صفحه بصورت حدودی است و مبلغ دقیق، متناسب با نوع و تعداد رمزارز و زمان دقیق انتقال رمزارز به کیف پول ایران اکسچنج محاسبه شده و در قسمت گزارش مبادلات قابل مشاهده خواهد بود',
      'message_sell_hint_matching_the_type_of_cryptocurrency_and_the_selected_blockchain_network':
          'در روش فروش مستقیم، حتما باید نوع رمزارز و شبکه بلاکچین انتخابی با نوع و شبکه رمز ارزی دارایی کاربر یکسان باشد',
      'message_sell_hint_introducing_crypto_man':
          'کریپتومن، سامانه تبدیل کریپتو (رمزارزها) به تومان است و به کاربران آدرس اختصاصی اعطا می کند',
      'message_sell_hint_description_crypto_man':
          'بمحض دریافت رمزارز در آدرس کریپتومن شما، سیستم بصورت اتوماتیک، یک سفارش فروش رمزارز برای شما ثبت می کند و مبلغ را به حساب بانکی شما منتقل می کند و نیازی به ثبت سفارش فروش رمزارز و برداشت تومان ندارید',
      'message_sell_hint_crypto_man_minimum_and_maximum_amount_of_cryptocurrency':
          'حداقل و حداکثر میزان ارسال رمزارز به آدرس کریپتومن خود را مورد توجه قرار دهید',
      'your_in_network': 'شما در شبکه',
      'memo_tag': 'ممو (تگ یا کامنت)',
      'memo_tag_hint':
          'عبارت تگ یا ممو یا کامنت، عبارتی است برای رمزارزهای موجود بر روی تعدادی از شبکه های بلاکچینی همچون ریپل، تون کوین و استلار که در کیف پول گیرنده نمایش داده می شود و فرستنده حتما باید ان را در هنگام ارسال رمزارز وارد کند',
      'send_to_personal_wallet': 'ارسال به کیف پول شخصی من',
      'keep_in_exchange_wallet': 'نگهداری در ولت ایران اکسچنج',
      'your_asset_add_to_iran_exchange':
          'رمزارز به حساب شما در صرافی ایران اکسچنج اضافه می شود و هر زمان می توانید بفروشید یا برداشت کنید.',
      'select_type_way': 'انتخاب روش @type',
      'sell_from_iran_exchange_wallet': 'فروش از ولت ایران اکسچنج',
      'will_be_sold_crypto_currency':
          'رمزارز موجود در کیف پول ایران اکسچنج شما فروخته می شود و نیازی به ارسال رمزارز ندارید.',
      'crypto_send_to_your_wallet':
          'رمزارز مستقیماً به آدرس کیف پولی که وارد می کنید ارسال می شود.',
      'fast_sell_crypto_man': 'فروش سریع (کریپتو من)',
      'personal_wallet_to_crypto_man_address':
          'رمزارز را از کیف پول شخصی خود به آدرس کریپتومن ارسال کنید، سپس سیستم، رمزارز شما را به تومان تبدیل کرده و بصورت اتوماتیک، به حساب بانکی شما واریز می کند.',
      'deposit_to_iran_exchange': 'واریز به کیف پول ایران اکسچنج',
      'desired_amount_will_deposited_to_iran_exchange_site':
          'درصورت فعال بودن تیک واریز به کیف پول ایران اکسچنج، مبلغ مورد نظر به کیف پول داخلی سایت واریز می شود و در صورت غیرفعال کردن این گزینه، امکان انتخاب حساب بانکی به جهت واریز تومان فراهم می شود',
      'direct_sell_and_submit_order': 'فروش مستقیم و ثبت سفارش',
      'use_your_wallet_txid':
          'رمزارز را از کیف پول شخصی خود به آدرس ایران اکسچنج ارسال کنید و با استفاده از TXID موجود در کیف پول خود، اقدام به ثبت سفارش فروش رمزارز نمایید.',
      'use_crypto_man_need_a_verified_bank_card':
          'برای استفاده از سامانه کریپتومن، احراز هویت سطح پایه الزامی می‌باشد. لطفا ابتدا احراز هویت خود را تکمیل و کارت بانکی خود را ثبت نمایید.',

      //errors
      'success': 'موفق',
      'error': 'خطا',
      'loading_order': 'در حال بارگزاری سفارشات',
      'error_occurred': 'خطایی رخ داده',
      'try_again': 'دوباره تلاش کنید',
      'no_result_found': 'هیچ نتیجه ای یافت نشد',
      'no_more_item_found': 'مورد بیشتری یافت نشد',
      'problem_in_getting_user_info': 'خطا در دریافت اطلاعات کاربری',
      'please_enter_text_message': 'لطفا متن پیام را وارد کنید',
      'mission_accomplished': 'عملیات با موفقیت انجام شد',
      'bad_request_error': "درخواست شما با خطا مواجه شد، لطفا مجددا تلاش کنید",
      'forbidden_error': "درخواست غیر مجاز، لطفا مجددا تلاش کنید",
      'unauthorized_error':
          "زمان استفاده از برنامه به اتمام رسید، لطفا مجددا وارد شوید",
      'not_found_error': "درخواست مورد نظر یافت نشد",
      'internal_server_error': "خطا در اتصال به سرور، لطفا مجددا تلاش کنید",
      'unknown_error': "خطای نامشخص، لطفا مجددا تلاش کنید",
      'timeout_error': "زمان درخواست به اتمام رسید، لطفا مجددا تلاش کنید",
      'default_error': "درخواست شما با خطا مواجه شد، لطفا مجددا تلاش کنید",
      'error_while_fetching_data': 'خطا در دریافت اطلاعات',

      // user
      'login': 'ورود',
      'mobile_number': 'شماره موبایل',
      'first_name': 'نام',
      'last_name': 'نام خانوادگی',
      'login_to_account': 'ورود به حساب کاربری',

      'minimum_price': 'حداقل مقدار @minPrice @symbol است',
      'maximum_price': 'حداکثر مقدار @maxPrice @symbol است',
      'maximum_decimal':
          'تعداد ارقام اعشاری نمیتواند از @maxDecimal بیشتر باشد',

      //crypto
      'best_crypto': 'ارز های برتر',
      'best_seller': 'پرفروش ترین',
      'newest': 'جدیدترین',
      'favorites': 'مورد علاقه ها',
      'dollar': '\$',
      'buy': 'خرید',
      'sell': 'فروش',
      'crypto_amount': 'مقدار (@name)',
      'toman_equivalent': 'معادل (تومان)',
      'final_price': 'مبلغ نهایی',
      'avg_final_price': 'مبلغ تقریبی',
      'amount_should_between': '* مقدار باید بین ',
      'until': 'تا',
      'be': 'باشد',
      'next_step': 'مرحله بعد',
      'choose_network': 'انتخاب شبکه انتقال',
      'buy_from_iran_exchange': 'خرید @currency از ایران اکسچنج',
      'sell_to_iran_exchange': 'فروش @currency به ایران اکسچنج',
      'please_choose_network': 'لطفا شبکه انتقال مورد نظر را انتخاب کنید',
      'amount_to': '@currency مقدار به',
      'amount_to_toman': 'مقدار به تومان',
      'payment_amount': 'مقدار پرداختی',
      'received_amount': 'مقدار دریافتی',
      'more': 'بیشتر',
      'crypto_not_active': '@type @cryptoName در حال حاضر غیر فعال است.',
      'blockchain_network_transfer_fee': 'هزینه انتقال شبکه',
      'wage': 'کارمزد',
      'you_have_balance_lack': 'مبلغ @balance تومان کمبود موجودی دارید.',

      //profile
      'account': 'حساب کاربری',
      'saved_wallets': 'ولت های ذخیره شده',
      'account_information': 'اطلاعات حساب کاربری',
      'discounts_and_rewards': 'تخفیف ها و جوایز',
      'introducing_friends': 'معرفی دوستان',
      'support': 'پشتیبانی',
      'privacy_policy': 'قوانین و مقررات',
      'logout': 'خروج از حساب کاربری',
      'toman': 'تومان',
      'authorization': 'احراز هویت',
      'wallet_balance': 'موجودی کیف‌پول',
      'no_bookmarks_found': 'هیچ نشان شده ای یافت نشد',
      'bank_cards': 'کارت های بانکی',
      'failed_operation': 'عملیات با خطا مواجه شد',
      'exchange_report': 'گزارش مبادلات',
      'transactions': 'تراکنش‌ها',
      'transactions_report': 'گزارش تراکنش ها',
      'reports': 'گزارشات',
      'account_security': 'امنیت حساب کاربری',

      // Profile security
      'security_login': 'امنیت ورود به حساب کاربری',
      'login_with_two_factor_authentication_activated':
          'ورود با Google Authenticator برای شما فعال شده است. از این پس، برای ورود به حساب کاربری لازم است کد تأییدی که از طریق اپلیکیشن Authenticator دریافت می‌کنید را وارد کنید',
      'by': ' با ',
      'inactive': ' غیرفعال ',
      'active': 'فعال',
      'otp_description':
          ' کردن این گزینه، هنگام ورود به حساب کاربری، یک کد تایید به شماره @mobile پیامک می‌شود. ',
      'for': '\nجهت',
      'deactivation': ' غیرفعال‌سازی، ',
      'totp_from_application': ' کد تأییدی که از طریق اپلیکیشن ',
      'authenticator': ' Authenticator ',
      'enter_what_you_receive_in_this_field':
          ' دریافت می‌کنید را در این قسمت وارد نمایید ',
      'request_deactivation': 'درخواست غیرفعال‌سازی',
      'login_security_settings': 'تنظیمات امنیتی ورود به حساب کاربری',
      'two_factor_authentication_step_one':
          'نصب اپلیکیشن Authenticator \n(google authenticator, microsoft authenticator)',
      'two_factor_authentication_step_two':
          'اسکن QR code یا وارد کردن کد در اپلیکیشن Authenticator',
      'two_factor_authentication_step_three':
          'کد تایید ۶ رقمی را در باکس زیر وارد و ارسال کنید.',
      'login_with_two_factor_authentication': 'ورود با تایید دو عاملی',
      'wallet_withdrawal_security_verification_code_text':
          'کد تایید ارسال شده از طریق پیامک به شماره موبایل @mobile را در این قسمت وارد نمایید.',
      'login_security_description':
          'با فعال کردن این گزینه، هنگام ورود به حساب کاربری، یک کد تایید از اپلیکیشن Authenticator خود دریافت خواهید کرد. این کد را جهت ورود به حساب، در ایران اکسچنج وارد کنید',

      //FAQ
      'category_of_questions': 'دسته بندی سوالات',
      'training_and_guidance': 'آموزش و راهنما',
      'no_question_found': 'سوالی  یافت نشد',

      //received factors
      'received_factors': 'فاکتور های دریافتی',
      'factors': 'فاکتور‌ها',
      'no_received_factor_found': 'فاکتور دریافتی موجود نیست',
      'no_more_received_factor': 'فاکتور دریافتی بیشتری موجود نیست',
      'invoice_details': 'جزئیات فاکتور',
      'payment_code': 'کد پرداخت',
      'the_part': 'بخش',
      'exchange_price': 'قیمت ارز',
      'product_price': 'مبلغ محصول',
      'total_amount': 'قیمت نهایی',
      'payment_deadline': 'آخرین مهلت پرداخت',
      'description': 'توضیحات',
      'pay_received_factor': 'پرداخت فاکتور',

      //security
      'close': 'بستن',
      'verification_code': 'کد تایید',
      'or': 'یا',
      'understand': 'متوجه شدم',
      'enter_wallet_otp': 'لطفا کد ارسال شده به شماره @mobile را وارد کنید',
      'enter_verification_code': 'وارد کردن کد تایید',
      'did_not_received_code': 'کد را دریافت نکرده‌اید؟',
      'please_wait_for_processing_wallet_balance':
          'سیستم در حال پردازش موجودی کیف پول شماست.\n لطفا صبر کنید.',

      //payments
      'payments': 'پرداخت ها',
      'amount': 'مبلغ',
      'verify_date': 'تاریخ تایید',
      'request_date': 'تاریخ درخواست',
      'settlement_date': 'تاریخ واریز',
      'more_details': 'جزئیات بیشتر',
      'no_payment_found': 'پرداختی یافت نشد',
      'no_more_payment_found': 'پرداخت دیگری یافت نشد',
      'payment_details': 'جزئیات پرداخت',
      'title': 'عنوان',

      //orders
      'order_details': 'جزئیات سفارش',
      'no_order_found': 'سفارشی یافت نشد',
      'no_more_order_found': 'سفارش بیشتری وجود ندارد',
      'cancel_order': 'لغو سفارش',
      'order_refunded_successfully': 'درخواست لغو سفارش شما ثبت شد',

      //wallet profile
      'still_dont_add_wallet': 'هنوز کیف پول رمزارز اضافه نکرده‌اید',
      'crypto_wallet_name_desc': 'مثال: ولت شخصی من، ولت محمد',
      'sure_you_want_to_delete_wallet':
          'آیا مطمئن هستید که می‌خواهید کیف پول انتخابی را حذف کنید؟',
      'delete_wallet': 'حذف کیف پول',

      //market
      'search_among_crypto': 'جستجو در میان ۲۰۰۰ رمزارز',
      'default': 'پیش فرض',
      'highest_price': 'بالاترین قیمت',
      'lowest_price': 'پایین ترین قیمت',

      // Survey
      'survey': 'پرسشنامه',
      'add_your_desired_crypto': 'افزودن رمزارز مورد نظر شما',
      'if_crypto_currency_you_want_not_in_list':
          'کاربر گرامی در صورتی که رمزارز مورد نظر شما در لیست زیر وجود ندارد، از طریق فرم درخواست اضافه کردن رمزارز را ثبت کنید',

      //support
      'choose_your_support_method': 'روش پشتیبانی خود را انتخاب کنید.',
      'online_chat_with_support': 'چت آنلاین با پشتیبانی',
      'message_to_support': 'پیام به پشتیبانی',
      'faq': 'سوالات متداول',
      'contact_support': 'تماس با پشتیبانی',
      'message_subject': 'موضوع پیام',
      'message_title': 'عنوان پیام',
      'message_content': 'متن پیام',
      'order_number': 'شماره سفارش',
      'order': 'سفارش',
      'new_message_to_support': 'پیام جدید به پشتیبانی',
      'attach_file': 'پیوست فایل',
      'up_to_three_picture_and_maximum_is_one_mg':
          'حداکثر ۳ تصویر Jpeg یا PNG حداکثر یک مگابایت',

      //tickets
      'tickets': 'پیام ها',
      'ticket_details': 'جزئیات پیام',
      'new_ticket': 'پیام جدید',
      'create_ticket': 'ایجاد پیام',
      'no_ticket_found': 'پیامی پیدا نشد',
      'no_more_ticket_found': 'پیام بیشتری وجود ندارد',
      'iranicard': 'ایرانیکارت',
      'downloaded_successfully': 'دانلود با موفقیت انجام شد',
      'download_failed': 'دانلود ناموفق بود',
      'please_first_insert_message': 'لطفا ابتدا یک پیام بنویسید',
      'close_ticket': 'بستن پیام',
      'max_image_count': 'حداکثر 3 عکس میتوانید ارسال کنید',
      'is_close_ticket': 'این پیام بسته شده است',
      'write_message': 'پیام خود را بنویسید ...',
      'error_loading_order': 'خطایی در دریافت سفارشات رخ داده است',
      'new_message_count': '@newMessageCount پیام جدید',

      //change server
      'change_server_address': 'تغییر آدرس سرور',

      // Custom alerts
      'notification': 'اعلان',
      'add_bank_card_need_auth':
          'برای افزودن کارت‌بانکی نیازمند احراز هویت می‌باشید',
      'go_to_auth': 'رفتن به صفحه احراز هویت',
      'fill_autho_alert_desc':
          'با تایید هویت خود می‌توانید امنیت حساب خود را افزایش دهید و بدون محدودیت معامله کنید. ',

      //Authorization
      'authorized': 'احراز شده',
      'upgrade_user_authorization': 'ارتقا سطح احراز',
      'send_otp': 'ارسال کد',
      'otp_code_should_contains_six_number': 'کد تایید باید شش رقمی باشد',
      'select_date': 'انتخاب تاریخ',
      'choose': 'انتخاب',
      'to_deposit_please_complete_your_authentication':
          'لطفاً برای واریز به کیف پول، ابتدا فرآیند احراز هویت خود را تکمیل نمایید.',
      'complete_authorization': 'تکمیل احراز هویت',
      'birth_date': 'تاریخ تولد',
      'cant_be_empty': 'فیلد فوق نمیتواند خالی باشد.',
      'national_code': 'کد ملی',
      'max_size_file_error': 'حداکثر حجم مدیا @size مگابایت است',
      'email': 'ایمیل',
      'yes': 'بله',
      'refuse': 'انصراف',

      //wallet
      'total_value_of_my_wallets': 'ارزش کل کیف‌پول‌های من',
      'deposit': 'واریز',
      'withdraw': 'برداشت',
      'my_wallets': 'کیف‌پول‌های من',
      'just_with_value': 'فقط دارای موجودی',
      'wallet_details': 'جزییات کیف پول',
      'destination_address': 'آدرس مقصد',
      'destination_wallet_address': 'آدرس ولت مقصد',
      'not_found_wallet':
          'متاسفانه کیف پولی متناسب با رمزارز @wallet و شبکه @network یافت نشد',
      'select_wallet': 'انتخاب کیف پول',
      'add_new_crypto_wallet': 'افزودن کیف پول جدید',
      'enter_crypto_wallet_name': 'نام کیف پول را وارد کنید',
      'enter_wallet_address': 'آدرس کیف پول را وارد کنید',
      'crypto_wallet_address_not_valid': 'آدرس کیف پول معتبر نیست',
      'crypto_wallet_memo_not_valid': 'ممو یا تگ کیف پول معتبر نیست',
      'add_wallet': 'افزودن ولت',
      'save_crypto_wallet': 'ذخیره ولت',
      'custom_title': 'عنوان دلخواه',
      'wallet_title_will_show_with_this_name':
          'کیف پول شما با این نام به شما نمایش داده می شود',
      'wallet_address': 'آدرس ولت',
      'crypto_wallet_address_desc': 'این آدرس باید مربوط به شبکه @name باشد.',
      'wallet_tag': 'ممو، تگ یا کامنت',
      'entry_wallet_network':
          'کیف پول متناسب با ارز @name و شبکه @network را وارد کنید',
      'choose_your_deposit_type': 'نوع واریز خود را انتخاب کنید.',
      'toman_deposit': 'واریز تومان',
      'cryptocurrency_deposit': 'واریز رمزارز',
      'content_copied': 'متن کپی شد',
      'not_add_bank_card_yet': 'هنوز کارت بانکی اضافه نکرده‌اید',
      'bank_account_information': 'کارت‌های بانکی',
      'rejected_due_to': 'به دلیل : @reason.',
      'tag_or_memo': 'آدرس تگ، ممو یا کامنت:',
      'tag_or_memo_in_network': 'آدرس تگ، ممو یا کامنت در شبکه @network',
      'memo_tag_caution':
          'ارز مورد نظر شما دارای ممو، تگ و یا کامنت می‌باشد، لطفا از صحت و وارد کردن‌ آن اطمینان حاصل کنید؛ در غیر این صورت، دارایی شما از بین می‌رود.',
      'up_to_price_by_toman': ' تا @price تومان',
      'deposit_to_wallet': "واریز به کیف پول",
      'transfer_network': 'شبکه انتقال',
      'deposit_address': 'آدرس واریز',
      'crypto_has_memo_tag':
          'ارز انتخابی شما دارای ممو (تگ یا کامنت) می‌باشد.لطفا در هنگام واریز @name از درستی کد مطمعن شوید.\nدر غیر این صورت دارایی شما از دست خواهد رفت.',
      'understand_memo_tag_necessity': 'از ضرورت ممو (تگ یا کامنت) اطلاع دارم.',
      'accept_and_continue': 'تأیید و ادامه',
      'choose_your_withdraw_type': 'نوع برداشت خود را انتخاب کنید.',
      'toman_withdraw': 'برداشت تومان',
      'cryptocurrency_withdraw': 'برداشت رمزارز',
      'withdrawal_price': 'مبلغ برداشتی',
      'settlement_request': 'درخواست تسویه',
      'withdraw_from_the_wallet': 'برداشت از کیف پول',
      'deactivated': 'غیر فعال',
      'retrieve_from_wallet': 'برداشت از کیف پول',

      // wallet charge
      'deposit_amount': 'مبلغ واریزی',
      'pay': 'پرداخت',
      'deposit_with_charge_id': 'واریز شناسه دار',
      'choose_gateway': 'انتخاب درگاه',
      'more_than_gateway_limit_alert':
          "به علت محدودیت های درگاه، شارژ بیشتر از @limit میلیون تومان، از طریق مراجعه به بانک و با شناسه پرداخت، انجام می شود.",
      'minimum_amount_charge':
          'حداقل مبلغ برای شارژ کیف پول باید @minimum تومان باشد',
      'maximum_amount_charge_gateway':
          'حداکثر مبلغ برای شارژ کیف پول باید @maximum تومان باشد',
      'just_enter_numeric_value': 'لطفا تنها مقدار عددی وارد کنید.',
      'select_the_card_number': 'انتخاب کارت بانکی',
      'has_no_verified_card': 'هیچ کارت تایید شده ای ندارید',
      'add_bank_card': 'افزودن کارت',
      'add_new_card': 'افزودن کارت جدید',
      'save_new_bank_card': 'ذخیره کارت بانکی',
      'edit_card': 'ویرایش کارت بانکی',
      'paste': 'چسباندن',
      'card_number': 'شماره کارت',
      'sheba_number': 'شبا',
      'enter_your_bank_card_number': 'شماره کارت بانکی خود را وارد کنید',
      'please_select_card_number': 'لطفا شماره کارت را انتخاب کنید',
      'bank_card_account_holder':
          'شماره کارت حتما باید به نام صاحب حساب کاربری باشد.',
      'redirecting': 'در حال انتقال ...',
      'please_wait': 'لطفا منتظر بمانید',
      'return_to_wallet': 'بازگشت به کیف پول',
      'wallet_charge_success': 'پرداخت با موفقیت انجام شد',
      'wallet_charge_fail': 'پرداخت ناموفق بود',
      'wallet_charge_success_desc':
          'تا لحظاتی دیگر مبلغ پرداخت شده در کیف‌پول شما شارژ می‌شود',
      'wallet_charge_waiting_desc': 'سیستم در حال بررسی وضعیت پرداخت شماست',
      'wallet_charge_fail_desc': 'متاسفانه کیف پول شما شارژ نشد',
      'purchase_gateway': 'درگاه پرداخت اینترنتی @gatewayName',
      'payment_status': 'وضعیت پرداخت',
      'edit': 'ویرایش',
      'select_as_default': 'انتخاب به عنوان پیش‌فرض',
      'sheba_number_must_be_24': 'شماره شبا باید 24 رقم باشد',

      // wallet deposit with id
      'please_insert_amount': 'لطفا مبلغ را وارد کنید',
      'charge_with_id': 'شارژ با شناسه',
      'charge_without_id': 'شارژ بدون شناسه',
      'receive_id_of_the_deposit': 'دریافت شناسه واریز',
      'current_balance': 'موجودی فعلی',
      'done_with_automatic_confirmation':
          'این نوع شارژ با تایید اتوماتیک انجام می‌شود.',

      // wallet deposit with id details
      'this_amount_should_be_through': 'این مبلغ باید ازطریق ',
      'satna_paya': 'ساتنا یا پايا',
      'deposited_into_the_account_of_paliz':
          ' به حساب شرکت اندیشه پردازان پالیز  با مشخصات زیر واریز شود.',
      'after_deposit_your_wallet_automatically_charged':
          'پس از واریز وجه به حساب مجموعه با شناسه ی زیر شارژ کیف پول شما به صورت اتوماتیک انجام می‌شود.',
      'source_account_information': 'اطلاعات حساب مبدا',
      'source_account_number': 'شبا حساب مبدا',
      'bank': 'بانک',
      'destination_account_information': 'اطلاعات حساب مقصد',
      'name_of_the_account_holder': 'نام صاحب حساب',
      'paliz_inc': 'شرکت اندیشه پردازان پالیز',
      'deposit_id': 'شناسه واریز',
      'account_number': 'شماره حساب',
      'careful_in_entering_the_amount_and_payment_id':
          'در وارد کردن مبلغ و شناسه پرداخت دقت کنید؛ در صورت مغایرت، وجه به حساب ایران اکسچنج واریز نشده و توسط بانک به حساب شما بازگردانده می‌شود.',
      'shortage_wallet_balance_description':
          'متاسفانه موجودی شما کافی نیست. مبلغ @shortageWalletBalance تومان  کمبود موجودی دارید.',

      //wallet charge without id
      'fill_all_added_deposit_proof':
          'همه فیلدهای مدارک واریز موجود را پر کنید',
      'send_documents': 'ارسال مدارک',
      'trace_id_not_empty': 'فیلد کدرهگیری نمی تواند خالی باشد.',
      'choose_image_desc': 'تصویر خود را انتخاب کنید',
      'proof_of_deposit': 'مدرک واریز',
      'enter_trace_code': 'کد رهگیری واریز خود را وارد کنید',
      'choose_image': 'انتخاب تصویر',
      'upload_deposit_receipt': 'بارگزاری رسید واریز',
      'add_new_image': 'افزودن تصویر جدید',
      'total_deposit_amount': 'مجموع مبالغ واریز',

      // custom login section
      'please_login_to_view_wallets':
          'برای مشاهده کیف پول‌های خود، لطفاً به حساب کاربری‌تان وارد شوید.',
      'please_login_to_view_bookmarks':
          'برای مشاهده نشان شده های خود ، لطفاً به حساب کاربری تان وارد شوید.',

      //fast access
      'portfolio': 'پورتفو',
      'orders': 'سفارش‌ها',
      'security': 'امنیت',
      'history': 'تاریخچه',

      //home portfo
      'see_all': 'مشاهده همه',
      'be_currency': 'به @currency',
      'total_value_of_your_portfolio': 'ارزش کل پورتفو شما',

      //wallet transaction
      'wallet_transactions': 'تراکنش کیف پول',
      'wallet_transaction_balance': 'موجودی کیف پول @currency',
      'wallet_currency': 'کیف پول @currency',
      'no_more_transactions': 'تراکنش بیشتری یافت نشد',
      'wallet_charge': 'شارژ کیف پول',
      'wallet_charge_display_id': 'کد پیگیری',
      'confirm_and_pay': 'تایید و پرداخت',
      'buy_from_iranicard': 'خرید از ایران اکسچنج',
      'sell_to_iranicard': 'فروش به ایران اکسچنج',
      'details': 'جزییات',
      'no_transaction_found':
          'تراکنشی برای شما ثبت نشده است.\nبرای شارژ کیف پول @currency خود، لطفاً دکمه "واریز" را انتخاب کنید.',
      'value': 'مقدار',

      //wallet transaction status
      'cancel': 'لفو شده',
      'pending': 'در دست بررسی',
      'waiting_to_pay': 'در انتظار پرداخت',
      'unsuccessful': 'ناموفق',
      'payed': 'پرداخت شده',
      'settlement': 'تسویه شده',
      'unknown': 'نامشخص',
      'fail': 'ناموفق',
      'expired_score': 'منقضی شده',
      'withdraw_pending': 'در انتظار برداشت',
      'deposit_pending': 'در انتظار واریز',
      'sell_to_iranicard_pending': 'در انتظار فروش',
      'buy_from_iranicard_pending': 'در انتظار خرید',
      'sell_pending': 'در انتظار فروش',
      'buy_pending': 'در انتظار خرید',
      'swap_withdraw_pending': 'در انتظار برداشت',
      'swap_withdraw': 'برداشت تبادل',
      'swap_deposit': 'واریز تبادل',
      'swap_deposit_pending': 'در انتظار واریز',
      'wallet_charge_pending': 'در انتظار شارژ',

      //ticket status
      'expert_to_user': 'از طرف کارشناس',
      'doing': 'در‌حال انجام',
      'closed': 'بسته شده',
      'answered': 'پاسخ داده شده',
      'waiting': 'در انتظار',
      'not_seen': 'دیده نشده',

      //payment status
      'cash_out_processing': 'در حال تسویه',
      'failed_settlement': 'تسویه ناموفق',
      'verify': 'تایید شده',
      'deleted': 'حذف شده',

      //order status
      'needs_docs_verification': 'نیاز به تایید مدارک',
      'in_progress': 'در دست بررسی',
      'forty_hour_consideration': 'بررسی ۷۲ ساعته',
      'canceled': 'لغو شده',
      'payment_is_not_confirmed': 'پرداخت تایید نشده',
      'returned': 'وجه به کاربر بازگشت شده',
      'finished': 'انجام شده',
      'waiting_to_pay_complete': 'در انتظار تکمیل پرداخت سفارش',
      'processing': 'در حال انجام',

      //bank cards status
      'rejected': 'رد شده',

      //wallet withdraw
      'withdraw_currency': 'برداشت @currency',
      'choose_cryptocurrency': 'انتخاب رمزارز',
      'withdrawal_network': 'شبکه برداشت',
      'all_stock': 'همه‌ موجودی',
      'withdrawal_amount': 'مقدار برداشت',
      'min_max_withdrawal_amount':
          'حداقل مقدار برداشت @min و حداکثر مقدار برداشت @max',
      'this_address_belongs_to_network':
          'این آدرس مربوط به شبکه @network می‌باشد.',
      'withdrawal_rate': 'میزان برداشت',
      'withdrawal_network_fee': 'هزینه شبکه برداشت ',
      'scan_wallet': 'اسکن کیف پول',
      'search_in_wallets': 'جستجو در کیف پول ها',
      'no_wallet_with_this_name_found': 'کیف پولی با این نام یافت نشد',
      'zero_balance_error': 'موجودی شما صفر است.',
      'please_select_desired_currency': 'لطفا رمز ارز مورد نظر را انتخاب کنید',
      'please_enter_withdrawal_amount': 'لطفا مقدار برداشت را وارد کنید',
      'please_select_wallet_address': 'لطفا آدرس ولت را انتخاب کنید',
      'please_enter_memo_tag': 'لطفا ممو/تگ/کامنت را وارد کنید',
      'currency_must_be_greater_than_min_value':
          'مقدار انتخابی باید از @minValue  @name بیشتر باشد',
      'wallet_balance_smaller_than_selected_amount':
          'مقدار انتخابی به همراه هزینه شبکه برداشت از موجودی کیف پول @name شما بیشتر است',
      'i_dont_have_memo': 'ممو تگ ندارم',
      'input_memo_tag_is_required':
          'وارد کردن ممو/تگ/ کامنت و یا پذیرفتن ضروری نبودن آن الزامی است.',

      // Withdraw hint
      'enter_amount_you_want_to_withdraw':
          'مبلغ موردنظر برای برداشت را وارد کنید.',
      'select_destination_account':
          'حساب مقصد را انتخاب نمایید (کارت بانکی یا شماره شبا باید قبلاً در حساب شما ثبت و تأیید شده باشد).',
      'submit_settlement_request': 'درخواست تسویه را ثبت کنید.',
      'withdrawal_amount_will_deposited':
          'مبلغ برداشت طی سیکل‌های بانکی به حساب انتخاب‌شده واریز خواهد شد. زمان واریز بسته به شبکه پرداخت بانکی ممکن است متفاوت باشد.',
      'if_you_need_to_follow_up':
          'در صورت نیاز به پیگیری، می‌توانید وضعیت برداشت را از بخش تراکنش‌های کیف‌پول تومان بررسی کنید.',
      'select_your_desired_crypto':
          'رمزارز و شبکه انتقال موردنظر خود را برای برداشت انتخاب کنید.',
      'enter_withdrawal_amount': 'مبلغ برداشت را وارد کنید.',
      'enter_destination_wallet_address': 'آدرس کیف پول مقصد را وارد کنید.',
      'if_cryptocurrency_requires_memo_tag':
          'در صورتی که رمزارز انتخابی نیاز به <b>ممو، تگ یا کامنت</b> دارد، حتما آن را نیز وارد کنید.',
      'make_sure_destination_wallet_match':
          'دقت نمایید که آدرس ولت مقصد با شبکه انتقال انتخابی هم‌خوانی داشته باشد.',
      'in_addition_be_sure_address_entered':
          'علاوه بر آدرس، حتماً <b>ممو، تگ یا کامنت (Comment/Memo/Tag)</b> را وارد نمایید. در غیر این صورت، از دست خواهد رفت.',

      // Deposit hint
      'cryptocurrency_wallet_recharge': 'شارژ کیف پول رمز ارزی',
      'select_your_desired_encryption':
          'رمزارز و شبکه انتقال موردنظر خود را انتخاب کنید.',
      'destination_wallet_will_displayed':
          'آدرس کیف پول مقصد (ایران‌اکسچنج) به شما نمایش داده می‌شود. لطفاً آن را کپی کنید.',
      'transfer_wallet_will_displayed':
          'از طریق کیف پول رمز ارزی یا صرافی خود، مبلغ موردنظر را به آدرس نمایش داده‌شده منتقل کنید.',
      'your_wallet_automatically_charged':
          'پس از تأیید تراکنش در شبکه، کیف پول شما به‌صورت خودکار شارژ خواهد شد.',
      'deposit_other_crypto_currencies_to_address':
          'واریز سایر رمزارزها به این آدرس ممکن است منجر به از دست دادن دارایی شما شود.',

      //barcode
      'barcode_not_found': 'بارکدی یافت نشد',
      'no_image_selected': 'تصویری انتخاب نشد',

      //trade alert
      'please_enter_desired_toman_amount':
          'لطفا مقدار تومان مورد نظر را وارد کنید',
      'please_enter_currency_amount':
          'لطفا مقدار @currency مورد نظر را وارد کنید',

      //invoice
      'free': 'رایگان',
      'transmission_network': 'شبکه انتقال',
      'transfer_fee': 'هزینه انتقال',
      'invoice': 'پیش فاکتور',
      'failed_purchase': 'پرداخت ناموفق',
      'please_retry_purchase': 'لطفا دوباره اقدام به ثبت سفارش نمایید.',
      'return': 'بازگشت',
      'factor_number': 'شماره فاکتور',
      'manual_factor_payment': 'پرداخت فاکتور دستی',
      'warnings': 'هشدار ها',
      'guidelines': 'راهنمایی ها',
      'by_fata_police_cryptocurrency_purchase_may_hold':
          'به دستور پلیس محترم فتا، سفارشات خرید رمزارز کاربران ممکن است تحت هولد ۷۲ ساعته قرار گیرد.',
      'completing_authentication_required':
          'تکمیل احراز هویت جهت انجام سفارش الزامی است.',
      'careful_when_choosing_transfer_network':
          'در انتخاب شبکه انتقال در زمان برداشت مستقیم دقت لازم را مبذول فرمایید. شبکه انتخابی نیاز است دقیقا با شبکه کیف پول دریافت کنند یکسان باشد.',
      'be_sure_enter_memo_if_needed':
          'چنانچه آدرس ولت مقصد دارای ممو است، حتما ممو را وارد نمایید؛ در غیر این صورت نیازی به وارد کردن ممو در قسمت مربوطه نیست.',
      'avoid_registering_timed_wallet_address':
          'از ثبت آدرس ولت زمان دار با توجه به امکان زمانبر بودن انجام تراکنش خودداری نمایید.',
      'be_sure_to_rear_order_details':
          'حتما پیش از اقدام به پرداخت وجه، جزئیات سفارش را مطالعه نموده و از صحت اطلاعات اطمینان حاصل نمایید.',
      'to_receive_transaction_hash_refer_to_order':
          'جهت دریافت هش تراکنش می توانید پس از تغییر وضعیت سفارش به انجام شده، به قسمت پیگیری سفارشات رجوع نمایید.',
      'exchange_fee_get_by_blockchain':
          ' این هزینه توسط شبکه بلاکچین از فرستنده اخذ می شود و ایران اکسچنج ذینفع نیست',
      'iran_exchanges_fee_depending_on_cryptocurrencies':
          'کارمزد ایران اکسچنج با توجه به تعداد رمزارز مورد مبادله متغیر است؛ بازه های دقیق کارمزدی را می توانید از قسمت شرایط و قوانین مشاهده نمایید',
      'type_and_quantity': 'نوع و تعداد',
      'rate_crypto': 'نرخ @crypto (۱x)',
      'currency_rate': 'نرخ @crypto',
      'interchange_wage': 'کارمزد مبادله',
      'bank_wage': 'کارمزد بانکی',
      'bank_payable_amount': 'مبلغ قابل پرداخت بانکی',
      'wallet_payable_amount': 'مبلغ پرداخت کیف پول',
      'use_wallet_balance': 'استفاده از موجودی کیف پول',
      'balance': 'موجودی',
      'official_invoice': 'فاکتور رسمی',
      'official_invoice_tooltip_description':
          'مطابق قانون سامانه مودیان در سفارش‌های خرید رمز ارز، به دلیل اینکه این سفارش‌ها از نوع تبدیل ارز محسوب می‌شوند، فاکتور رسمی فقط بابت مبلغ کارمزد و مالیات بر ارزش افزوده آن صادر می‌گردد و معادل با ۱۰ درصد از کارمزد ایران اکسچنج، به فاکتور شما افزوده خواهد شد',
      'vat': 'مالیات بر ارزش افزوده',
      'factor': 'فاکتور',
      'discount_code': ' کد تخفیف',
      'remove': 'حذف',
      'apply': 'اعمال',

      //invoice sell
      'confirm_transaction_link': 'لینک تایید تراکنش',
      'transaction_link_cannot_be_empty':
          'لینک تایید تراکنش نمی تواند خالی باشد.',
      'buy_crypto_with_high_value':
          'برای خرید رمز ارز با مبلغ بالای @value میلیون تومان٬ حتما باید کیف پول تومانی خود را شارژ کنید و سپس اقدام به خرید رمز ارز نمایید.',
      'does_not_have_enough_crypto_in_wallet':
          'متاسفانه موجودی شما برای فروش کافی نمی باشد. نسبت به افزایش موجودی کیف پول @crypto خود اقدام نمایید.',
      'increase_balance': 'افزایش موجودی',

      //term and condition
      'iran_exchange_terms_and_conditions': 'قوانین و مقررات ایران اکسچنج',
      'no_terms_and_conditions_found': 'قوانین و مقرراتی یافت نشد',

      //referral
      'create_referral_code_desc':
          'شما با ساختن کد دعوت می‌توانید دوستان خود را به ایران اکسچنج دعوت کنید و به هر خرید موفق آنان از ایران اکسچنج، شما نیز در سود خرید، شریک باشید.',
      'user': 'کاربر',
      'earn_money_from_iranexchange': 'کسب درآمد از ایران اکسچنج',
      'create_referral_code': 'ساخت کد دعوت',
      'wait_for_settle_price_desc':
          '@waitForSettlePrice تومان برای شما در دست بررسی برای تسویه است و پس از تایید، به حساب شما واریز خواهد شد.',
      'withdrawable_income': 'درآمد قابل برداشت',
      'withdraw_request': 'درخواست برداشت',
      'your_referral_code': 'کد معرف شما',
      'sum_of_invited': 'تعداد دعوت شدگان',
      'sum_of_income': 'مجموع درآمد',
      'depositiable': 'قابل برداشت',
      'incomes': 'درآمدها',
      'no_referral_income_found': 'درآمدی یافت نشد',
      'no_more_referral_income_found': 'درآمد بیشتری وجود ندارد',
      'people': 'نفر',
      'invited': 'دعوت شدگان',
      'no_referral_user_found': 'کاربری دعوت شده ای یافت نشد',
      'no_more_referral_user_found': 'کاربری دعوت شده بیشتری یافت نشد',

      //referral status
      'waiting_for_settlement': 'در حال تسویه',
      'use_score': 'استفاده شده',
      'get_score': 'دریافت شده',
      'not_settlement': 'تسویه نشده',

      //wallet info modal
      'digital_currency_deposit': 'مراحل واریز رمزارز',
      'choose_password_amount_network_step':
          'ابتدا رمزارز، تعداد و شبکه انتقال مورد نظر خود را انتخاب کنید.',
      'copy_wallet_address_step':
          'آدرس ولت نمایش داده شده را کپی یا اسکن کنید و مقدار رمزارز مورد نظر را در شبکه‌ی انتخابی به آن ارسال نمایید.',
      'copy_transaction_code_after_transfer_step':
          'پس از انجام انتقال رمزارز، کد تایید تراکنش را از جزییات تراکنش در مبدا انتقال کپی کرده و در کادر لینک تایید تراکنش زیر اضافه کنید.',

      //update related
      'update': 'به روزرسانی',
      'upToDate': 'آخرین ورژن',
      'updateAvailable': 'به روزرسانی موجود است',
      'mashe': 'به روزرسانی اجباری',
      'preMashe': 'به زودی منقضی میشود',
      'app': 'اپلیکیشن ',
      'new_version': 'نسخه جدید اپلیکیشن ',
      'update_available': ' خود را به‌روزرسانی کنید!',
      'released': ' منتشر شد!',
      'new_version_changes': 'تغییرات نسخه‌ی جدید:',
      'last_version': 'آخرین نسخه اپلیکیشن',
      'has_been_installed': 'نصب شد',
      'version_changes': 'تغییرات این نسخه',
      'remind_me_later': 'بعدا یادآوری کن',

      //recent completed order
      'your_order': 'سفارش شما ',
      'in_date': ' در تاریخ ',
      'done_successfully': ' با موفقیت انجام شده است.',
      'increase_satisfaction_desc':
          'با بهبود کدام یک از موارد زیر، می‌توانیم میزان رضایت شما، از خدمات ایران اکسچنج را بیشتر کنیم؟',
      'submit_score': 'ثبت امتیاز',
      'score_later': 'بعدا امتیاز می‌دهم',
      'rate_your_buy_experience': 'به تجربه‌ی خرید خود، چه امتیازی می‌دهید؟',
      'inappropriate_expert_response': 'پاسخگویی نامناسب کارشناس',
      'delay_in_providing_services': 'تاخیر در ارائه خدمات',
      'defects_in_the_process_of_purchasing_or_receiving_services':
          'نقص در روند خرید یا دریافت خدمات',
      'not_solving_the_problem_or_solving_the_problem':
          'عدم رفع مشکل یا حل مساله',
      'the_complexity_and_difficulty_of_working_with_the_application':
          'پیچیدگی و سختی کار با اپلیکیشن',
      'the_inappropriateness_of_the_final_price': 'نامناسب بودن قیمت نهایی',
      'respectful_behavior_of_the_expert': 'رفتار محترمانه‌تر کارشناس',
      'faster_handling_of_problems': 'رسیدگی سریع‌تر به مشکلات',
      'speed_and_quality_in_providing_services': 'سرعت و کیفیت در ارائه خدمات',
      'providing_better_advice_and_guidance': 'ارائه مشاوره و راهنمایی بهتر',
      'improving_the_buying_process': 'بهبود روند‌ خرید',
      'more_reasonable_price': 'قیمت مناسب‌تر',
      'effective_and_friendly_expert_communication':
          ' ارتباط مؤثر و دوستانه کارشناس',
      'speed_of_action_in_providing_services': 'سرعت عمل در ارائه خدمات',
      'providing_sufficient_and_clear_information': 'ارائه اطلاعات کافی و شفاف',
      'attractive_discounts_and_offers': 'تخفیف‌ها و پشنهادات جذاب',
      'simplicity_and_ease_of_working_with_the_application':
          'سادگی و راحتی کار با اپلیکیشن',
      'appropriateness_of_the_final_price': 'مناسب بودن قیمت نهایی',
      'other_reasons': 'دلیل دیگر',

      //DataTime
      'hour': 'ساعت',

      //factor
      'manual_factor': 'فاکتور دستی',
      'deposit_to_account': 'واریز به حساب',
      'total_cost': 'مجموع کل',
      'gateway': 'پرداخت از طریق درگاه',

      //order details
      'status': 'وضعیت',
      'observe': 'مشاهده',
      'attachments': 'پیوست ها',
      'score_of_this_order': 'امتیاز این سفارش',
      'order_date': 'تاریخ سفارش',
      'symbol': 'نماد',
      'your_wallet_address': 'آدرس کیف پول شما',
      'transaction_id': 'شناسه تراکنش',
      'price': 'قیمت',
      'order_amount': 'میزان سفارش',
      'product_price_at_the_time_of_order': 'قیمت رمزارز زمان درخواست',
      'currency_price_at_the_time_of_order': 'قیمت دلار زمان درخواست',
      'custodial': 'کیف پول داخلی',
      'discount': 'تخفیف',
      'order_payment': 'مبلغ سفارش',
      'order_type': 'نوع سفارش',

      //stock
      'notify_me_when_activated': 'فعال شد خبرم کنید',
      'dont_inform_me_anymore': 'نیازی نیست خبرم کنید',
      'notify_you_asap_product_available':
          'به محض موجود شدن محصول، شما را مطلع خواهیم کرد.',
      'product_availability_notif_disabled':
          'اعلان موجود شدن محصول برای شما غیرفعال شد.',

      //under development
      'under_development': 'در حال توسعه',

      //page not found
      'page_not_found':
          'متاسفانه صفحه مورد نظر شما پیدا نشد.\nلطفا مجدد تلاش کنید.',

      //permission
      'access': 'دسترسی',
      'access_notification_permission':
          'با فعال کردن ارسال  نوتیفیکیشن‌ها، اولین نفر از تمامی اطلاعیه های مهم، تخفیف ها و جشنواره‌ها با‌خبر شوید.',
      'allow': 'اجازه می‌دهم',

      //intro
      'intro': 'مقدمه',
      'next': 'بعدی',
      'previous': 'قبلی',
      'welcome_to_iranicard_s_specialized_crypto':
          'به صرافی تخصصی رمزارز ایرانیکارت \n خوش آمدید!',
      'buy_and_sell_more_than_five_thousand_crypto':
          'خرید و فروش بیش از ۲۰۰۰ رمزارز در صرافی ایران اکسچنج',
      'trade_more_than_five_thousand_crypto':
          'معامله بیش از ۲۰۰۰ رمزارز مختلف در \n ایران اکسچنج',
      'with_keeping_and_selling_capability':
          'با امکان خریداری،نگهداری و فروش رمزارزها',
      'iran_exchange_start_of_investing_journey':
          'ایران اکسچنج، شروعی برای سفر \nسرمایه گذاری',
      'fast_easy_trading': 'انجام معاملات به آسانی، در کوتاه‌ترین زمان ممکن',

      //crypto man
      'crypto_man': 'کریپتومن',
      'crypto_man_alert_description':
          'کاربر گرامی،در صورتی که فروش شما از طریق کریپتومن به صورت خودکار انجام نشد لطفا فقط با کارشناسان پشتیبانی ارتباط برقرار نمایید و از ثبت لینک تایید تراکنش به صورت دستی اکیداً خودداری فرمایید.',

      //no internet (need translation for when come from iranicard)
      'no_internet': 'دسترسی به اینترنت موجود نیست',
      'no_internet_desc': 'لطفا اینترنت خود را بررسی کنید',
      'wifi_setting': 'وای فای',
      'cellular_setting': 'داده همراه',
      'go_to_setting_for_network_connection':
          'جهت فعال کردن اینترنت به تنظیمات تلفن همراه خود بروید',
      'retry': 'تلاش مجدد',

      // Swap
      'swap': 'تبادل',
      'swap_title': 'تبادل (Swap)',
      'from': 'از',
      'to': 'به',
      'available_balance': 'موجودی دردسترس',
      'exchange_rate': 'نرخ تبدیل',
      'converting': '... در حال تبدیل',
      'entered_amount_less_than_allowed':
          'مقدار وارد شده کمتر از مقدار مجاز است.',
      'swap_confirm': 'تایید تبادل',
      'pay_method': 'روش پرداخت',
      'rate_fee': 'کارمزد تبدیل',
      'second': 'ثانیه',
      'updating_price': 'درحال بروزرسانی قیمت ...',
      'price_will_be_updated_every_other_seconds':
          'قیمت‌ها به‌صورت خودکار هر @time ثانیه بروزرسانی می‌شوند.',
      'swap_min_max_value':
          'حداقل مقدار تبادل @min_amount و\nحداکثر @max_amount @fa_name',
      'swap_min_amount_error':
          ' حداقل مقدار تبادل @min_amount @fa_name می باشد.',
      'swap_max_amount_error':
          'حداکثر مقدار تبادل @max_amount @fa_name می باشد.',
      'do_not_have_enough_balance_for_swap':
          'متاسفانه موجودی شما برای تبادل کافی نمی باشد. نسبت به افزایش موجودی کیف پول @crypto خود اقدام نمایید.',

      // Swap statue
      'progress': 'در حال انجام',

      // Swap history
      'swap_history': 'گزارش تبادلات',
      'swap_volume': 'حجم تبادل',
      'swap_rate': 'نرخ تبدیل',
      'swap_details': 'جزئیات تبادل',
      'last_swaps_transactions': '۵ سفارش اخیر',
      'swap_date': 'تاریخ تبادل',
      'swap_fee': 'کارمزد تبدیل',
      'payment_method': 'روش پرداخت',
      'swap_request_result_detail':
          'جزئیات این درخواست در تاریخچه تبادل‌های شما قابل مشاهده است.',
      'Your_swap_request_is_being_reviewed': 'تبادل شما با موفقیت انجام شد',

      // Discount crypto
      'discount_crypto': 'کریپتو تخفیف دار',
      'discount_tether': 'تتر تخفیفی',
      'buy_crypto_with_discount': 'خرید @crypto تخفیفی',
      'best_price': 'بهترین قیمت',
      'fixed_and_unlimited_rate':
          '<b>نرخ قطعی و نامحدود:</b> در صرافی های OTC که در آنها نرخ بصورت قطعی و نامحدود عرضه می شود، تمامی کاربران می توانند حداقل و حداکثر میزان مجاز ثبت سفارش را با این نرخ درخواست نمایند و با افزایش حجم سفارش، هیچ افزایش نرخی اتفاق نخواهد افتاد.',
      'variable_and_capped_rate':
          '<b>نرخ متغیر و محدود:</b> در صرافی های P2P که در آنها نرخ بصورت متغیر و محدود عرضه می شود، نرخ نمایش داده شده برابر با حداقل میزان مجاز ثبت سفارش است و با افزایش حجم سفارش، نرخ نهایی نیز افزایش خواهد یافت.',
      'ease_of_purchase':
          '<b>سهولت خرید:</b> در حالت خرید آسان، کاربر امکان پرداخت مستقیم وجه در درگاه بانکی را دارد ولی در حالت دیگر ملزم به شارژ حساب کاری از طریق واریز بانکی است.',
      'price_in_other_exchange': 'قیمت در صرافی ها',
      'wallex': 'والکس',
      'nobitex': 'نوبیتکس',
      'ramzinex': 'رمزینکس',
      'tether_land': 'تترلند',
      'aban_tether': 'آبان تتر',
      'this_service_not_available': 'در حال حاضر این سرویس در دسترس نمی باشد.',
      'buy_until_time': 'تا خرید بعدی @time',
      'if_unsuccessful_please_try_again':
          'در صورت ناموفق بودن پرداخت، لطفاً ۳۰ دقیقه بعد دوباره تلاش کنید.',

      //user session
      'no_session_found': 'دستگاهی یافت نشد',
      'no_more_session_found': 'دستگاه بیشتری وجود ندارد',
      'login_history': 'تاریخچه ورود',
      'active_devices': 'دستگاه های فعال',
      'terminate_session': 'حذف نشست',
      'are_you_sure_to_terminate_session': 'آیا از حذف این نشست اطمینان دارید؟',

      //tether gold
      'tether_gold': 'تتر گلد',
      '18_karat_gold': 'طلا ۱۸ عیار',
      'grams': 'گرم',
      'amount_to_gram': 'مقدار به گرم',
      'price_of_1_gram_of_18_karat_gold': 'قیمت ۱ گرم طلای ۱۸ عیار',
    },
  };
}

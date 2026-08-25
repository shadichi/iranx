//All possible status flags wil be here
//wallet transaction related status : {waiting_to_pay, unsuccessful, payed, cancel, success, pending}
//ticket related status : {pending, doing, closed, answered, seen, waiting, expert_to_user, not-seen}
//if you add new status please comment status usage here
enum StatusFlags {
  //wallet transaction
  waiting_to_pay,
  unsuccessful,
  payed,
  cancel,
  success,
  settlement, //also use for referral
  expired_score,
  fail,

  //equal to pending
  withdraw_pending,
  deposit_pending,
  sell_to_iranicard_pending,
  buy_from_iranicard_pending,
  wallet_charge_pending,
  sell_pending,
  buy_pending,

  //ticket
  doing,
  closed,
  answered,
  waiting,
  expert_to_user,
  not_seen,

  //bank cards
  rejected,

  //payment
  cash_out_processing,
  failed_settlement,
  verify,
  deleted,

  //orders
  needs_docs_verification,
  in_progress,
  forty_hour_consideration,
  canceled,
  payment_is_not_confirmed,
  returned,
  finished,
  waiting_to_pay_complete,
  processing,

  //totp
  waiting_approve,
  active,
  inactive,
  waiting_cancel,
  no_wallet_address,
  not_registered_yet,

  //config status
  upToDate, //no update
  updateAvailable, //has update
  mashe, //force update
  preMashe, //pre deprecated
  //referral
  waiting_for_settlement,
  not_settlement, //backend sent deposit but here we use `not_settlement` for better understanding
  use_score,
  get_score,

  //charge wallet payment status
  charge_wallet_success,
  charge_wallet_waiting,
  charge_wallet_fail,

  //Use for de-active withdraw and deposit modal
  deactivated,

  //ticket and //wallet transaction //bank cards
  pending,
  deny,

  // swap
  // PROGRESS
  // SUCCESS
  // CANCEL
  progress,
  swap_withdraw_pending,
  swap_deposit_pending,

  //other
  unknown,
}

//We have only 5 types of statuses
//Each status flag will be present in one of these types
enum StatusType { error, success, warning, inProgress, info }

//for each and every status flag, we need to convert it to its corresponding status flag
StatusFlags changeStringToStatusFlags(String? flag) {
  switch (flag) {
    case 'waiting_to_pay':
      return StatusFlags.waiting_to_pay;
    case 'unsuccessful':
      return StatusFlags.unsuccessful;
    case 'payed':
      return StatusFlags.payed;
    case 'cancel':
      return StatusFlags.cancel;
    case 'success':
      return StatusFlags.success;

    case 'pending':
      return StatusFlags.pending;
    case 'deny':
      return StatusFlags.deny;

    case 'withdraw_pending':
      return StatusFlags.withdraw_pending;
    case 'deposit_pending':
      return StatusFlags.deposit_pending;
    case 'sell_to_iranicard_pending':
      return StatusFlags.sell_to_iranicard_pending;
    case 'buy_from_iranicard_pending':
      return StatusFlags.buy_from_iranicard_pending;
    case 'wallet_charge_pending':
      return StatusFlags.wallet_charge_pending;
    case 'sell_pending':
      return StatusFlags.sell_pending;
    case 'buy_pending':
      return StatusFlags.buy_pending;

    case 'settlement':
      return StatusFlags.settlement;
    case 'expired_score':
      return StatusFlags.expired_score;
    case 'fail':
      return StatusFlags.fail;
    case 'doing':
      return StatusFlags.doing;
    case 'closed':
      return StatusFlags.closed;
    case 'answered':
      return StatusFlags.answered;
    case 'seen':
      return StatusFlags.pending;
    case 'waiting':
      return StatusFlags.waiting;
    case 'expert_to_user':
      return StatusFlags.expert_to_user;
    case 'not-seen':
      return StatusFlags.not_seen;
    case 'cashout_processing':
    case 'system_cashout_processing':
      return StatusFlags.cash_out_processing;
    case 'failed_settlement':
      return StatusFlags.failed_settlement;
    case 'verify':
      return StatusFlags.verify;
    case 'deleted':
      return StatusFlags.deleted;

    //bank cards status
    case 'rejected':
      return StatusFlags.rejected;

    //totp status
    case 'waiting_approve':
      return StatusFlags.waiting_approve;
    case 'active':
      return StatusFlags.active;
    case 'inactive':
      return StatusFlags.inactive;
    case 'waiting_cancel':
      return StatusFlags.waiting_cancel;
    case 'no_wallet_address':
      return StatusFlags.no_wallet_address;
    case 'not_registered_yet':
      return StatusFlags.not_registered_yet;

    //referral status
    case 'waiting_for_settlement':
      return StatusFlags.waiting_for_settlement;
    case 'deposit':
      return StatusFlags.not_settlement;
    case 'use_score':
      return StatusFlags.use_score;
    case 'get_score':
      return StatusFlags.get_score;

    //orders status
    case 'needs_docs_verificaion':
      return StatusFlags.needs_docs_verification;
    case 'in_progress':
    case 'IC_system_checking':
      return StatusFlags.in_progress;
    case 'forty_hour_consideration':
      return StatusFlags.forty_hour_consideration;
    case 'canceled':
      return StatusFlags.canceled;
    case 'payment_is_not_confirmed':
      return StatusFlags.payment_is_not_confirmed;
    case 'returned':
      return StatusFlags.returned;
    case 'finished':
      return StatusFlags.finished;
    case 'waiting_to_pay_complete':
      return StatusFlags.waiting_to_pay_complete;
    case 'Processing':
      return StatusFlags.processing;

    //config status
    case 'upToDate':
      return StatusFlags.upToDate;
    case 'updateAvailable':
      return StatusFlags.updateAvailable;
    case 'mashe':
      return StatusFlags.mashe;
    case 'preMashe':
      return StatusFlags.preMashe;

    //charge wallet payment status
    case 'gateway_payed':
    case 'gateway_payed_wallet_payed':
    case 'gateway_payed_wallet_unsuccessful':
    case 'gateway_payed_wallet_waiting_to_pay':
      return StatusFlags.charge_wallet_success;
    case 'gateway_waiting_to_pay':
      return StatusFlags.charge_wallet_waiting;
    case 'gateway_unsuccessful':
    case 'unknown_status':
      return StatusFlags.charge_wallet_fail;

    case 'deactivated':
      return StatusFlags.deactivated;

    // swap status
    case 'progress':
      return StatusFlags.progress;
    case 'swap_withdraw_pending':
      return StatusFlags.swap_withdraw_pending;

    case 'swap_deposit_pending':
      return StatusFlags.swap_deposit_pending;

    default:
      return StatusFlags.unknown;
  }
}

//Since we have 5 types of statuses and each status type has some status flags
//We need to map each status type to its corresponding status flags

//each provided new status flag will be mapped to its corresponding status type
Map<StatusType, List<StatusFlags>> statusTypeMap = {
  StatusType.success: [
    StatusFlags.settlement,
    StatusFlags.payed,
    StatusFlags.success,
    StatusFlags.verify,
    StatusFlags.finished,
    StatusFlags.upToDate,
    StatusFlags.get_score,
    StatusFlags.active,
    StatusFlags.charge_wallet_success,
  ],
  StatusType.info: [
    StatusFlags.expert_to_user,
    StatusFlags.doing,
    StatusFlags.closed,
    StatusFlags.answered,
    StatusFlags.waiting,
    StatusFlags.unknown,
    StatusFlags.returned,
    StatusFlags.use_score,
    StatusFlags.deactivated,
  ],
  StatusType.warning: [
    StatusFlags.pending,
    StatusFlags.withdraw_pending,
    StatusFlags.deposit_pending,
    StatusFlags.buy_from_iranicard_pending,
    StatusFlags.sell_to_iranicard_pending,
    StatusFlags.wallet_charge_pending,
    StatusFlags.sell_pending,
    StatusFlags.buy_pending,
    StatusFlags.preMashe,
    StatusFlags.needs_docs_verification,
  ],
  StatusType.error: [
    StatusFlags.unsuccessful,
    StatusFlags.cancel,
    StatusFlags.failed_settlement,
    StatusFlags.expired_score,
    StatusFlags.deleted,
    StatusFlags.canceled,
    StatusFlags.payment_is_not_confirmed,
    StatusFlags.mashe,
    StatusFlags.fail,
    StatusFlags.not_settlement,
    StatusFlags.inactive,
    StatusFlags.rejected,
    StatusFlags.charge_wallet_fail,
    StatusFlags.deny,
  ],
  StatusType.inProgress: [
    StatusFlags.waiting_to_pay,
    StatusFlags.cash_out_processing,
    StatusFlags.in_progress,
    StatusFlags.processing,
    StatusFlags.waiting_for_settlement,
    StatusFlags.forty_hour_consideration,
    StatusFlags.waiting_to_pay_complete,
    StatusFlags.updateAvailable,
    StatusFlags.waiting_cancel,
    StatusFlags.waiting_approve,
    StatusFlags.not_seen,
    StatusFlags.charge_wallet_waiting,
    StatusFlags.progress,
  ],
};

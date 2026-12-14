#' Get all accounts associated with the authenticated user
#'
#' @return Data frame with one row per account and columns: `account_id`,
#'   `type`, `currency`, `alias`
#' @export
ibkr_portfolio_accounts <- function() {
  resp <- ibkr_get("/portfolio/accounts")

  do.call(rbind, lapply(resp, function(a) {
    data.frame(
      account_id = scalar_or_na(a$accountId, NA_character_),
      type       = scalar_or_na(a$type,      NA_character_),
      currency   = scalar_or_na(a$currency,  NA_character_),
      alias      = scalar_or_na(a$accountAlias %||% a$alias, NA_character_),
      stringsAsFactors = FALSE
    )
  }))
}

#' Get portfolio summary for an account
#'
#' Returns cash balances and other high-level account metrics as a named list.
#' Each element corresponds to a summary field returned by the IBKR API (e.g.
#' `totalcashvalue`, `netliquidation`, `availablefunds`).
#'
#' @param account_id IBKR account ID string (e.g. `"U1234567"`)
#' @return Named list of summary fields. Each field is itself a list containing
#'   `amount`, `currency`, and `isNull`
#' @export
ibkr_portfolio_summary <- function(account_id) {
  ibkr_get(sprintf("/portfolio/%s/summary", account_id))
}

#' Get current positions for an account
#'
#' @param account_id IBKR account ID string
#' @param sort Field to sort by (default: `"position"`). Other valid values:
#'   `"conid"`, `"description"`, `"mktValue"`, `"unrealizedPnl"`
#' @param direction Sort direction: `"a"` for ascending (default), `"d"` for
#'   descending
#' @return Data frame with one row per position and columns: `conid`, `symbol`,
#'   `position`, `mkt_price`, `mkt_value`, `avg_cost`, `avg_price`,
#'   `unrealised_pnl`, `realised_pnl`, `currency`. Returns an empty data frame
#'   if no positions are open.
#' @export
ibkr_portfolio_positions <- function(account_id, sort = "position", direction = "a") {
  resp <- ibkr_get(
    sprintf("/portfolio2/%s/positions", account_id),
    params = list(sort = sort, direction = direction)
  )

  if (length(resp) == 0) {
    message("No open positions found for account ", account_id)
    return(data.frame())
  }

  do.call(rbind, lapply(resp, function(pos) {
    data.frame(
      conid          = as.integer(pos$conid %||% NA_character_),
      symbol         = pos$description         %||% NA_character_,
      position       = pos$position            %||% NA_real_,
      mkt_price      = pos$marketPrice         %||% NA_real_,
      mkt_value      = pos$marketValue         %||% NA_real_,
      avg_cost       = pos$avgCost             %||% NA_real_,
      avg_price      = pos$avgPrice            %||% NA_real_,
      unrealised_pnl = pos$unrealizedPnl       %||% NA_real_,
      realised_pnl   = pos$realizedPnl         %||% NA_real_,
      currency       = pos$currency            %||% NA_character_,
      stringsAsFactors = FALSE
    )
  }))
}

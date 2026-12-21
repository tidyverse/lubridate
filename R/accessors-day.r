#' @include periods.r
NULL

#' Get/set days component of a date-time
#'
#' @details `mday()` and `yday()` return the day of the month and day of the year
#'   respectively. `day()` and `day<-()` are aliases for `mday()` and `mday<-()`.
#' @param x a POSIXct, POSIXlt, Date, chron, yearmon, yearqtr, zoo, zooreg, timeDate,
#'   xts, its, ti, jul, timeSeries, or fts object.
#' @param label Logical. For `wday()`, `TRUE` returns day names as an ordered
#'   factor. `FALSE` returns day numbers.
#' @param abbr logical. Only available for wday. FALSE will display the day of the week
#'   as an ordered factor of character strings, such as "Sunday." TRUE will display an
#'   abbreviated version of the label, such as "Sun". abbr is disregarded if label =
#'   FALSE.
#' @param value For `wday<-()`, a number or a full or abbreviated English
#'   weekday name. For numbers, `week_start` sets which day is `1`.
#' @param week_start First day of the week. Specify `1` for Monday through `7`
#'   for Sunday, or use a full or abbreviated English weekday name. The default
#'   is Sunday. Set `options(lubridate.week.start = ...)` to change the default.
#'
#'   When `label = FALSE`, `wday()` numbers the days from `1` at the start of the
#'   week. When `label = TRUE`, the first level of the ordered factor is the
#'   first day of the week.
#' @param locale locale to use for displayed day names. Default to current locale.
#' @return `wday()` returns the day of the week as a number when `label = FALSE`
#'   or as an ordered factor when `label = TRUE`.
#' @keywords utilities manip chron methods
#' @examples
#' x <- as.Date("2009-09-02")
#' wday(x) # 4
#' wday(x, label = TRUE) # Wed
#'
#' wday(x, week_start = 1) # 3
#' wday(x, week_start = 7) # 4
#'
#' wday(x, label = TRUE, week_start = 7) # Wed (Sun is the first level)
#' wday(x, label = TRUE, week_start = 1) # Wed (Mon is the first level)
#'
#' monday <- as.Date("2024-01-01")
#' wday(monday, week_start = "Tuesday") # 7
#' wday(monday, label = TRUE, week_start = 2, locale = "C") # Mon, Tue first
#'
#' wday(ymd(080101))
#' wday(ymd(080101), label = TRUE, abbr = FALSE)
#' wday(ymd(080101), label = TRUE, abbr = TRUE)
#' wday(ymd(080101) + days(-2:4), label = TRUE, abbr = TRUE)
#'
#' x <- as.Date("2009-09-02")
#' yday(x) # 245
#' mday(x) # 2
#' yday(x) <- 1 # "2009-01-01"
#' yday(x) <- 366 # "2010-01-01"
#' mday(x) > 3
#' @export day mday
day <- function(x) {
  UseMethod("mday")
}

#' @rdname day
#' @export
mday <- day

#' @rdname day
#' @export
wday <- function(x, label = FALSE, abbr = TRUE,
                 week_start = getOption("lubridate.week.start", 7),
                 locale = Sys.getlocale("LC_TIME")) {
  UseMethod("wday")
}

#' @export
wday.default <- function(x, label = FALSE, abbr = TRUE,
                         week_start = getOption("lubridate.week.start", 7),
                         locale = Sys.getlocale("LC_TIME")) {
  wday.numeric(
    as.POSIXlt(x, tz = tz(x))$wday + 1,
    label = label,
    abbr = abbr,
    locale = locale,
    week_start = week_start)
}

.shift_wday_names <- function(names, week_start = 7) {
  if (week_start != 7) {
    c(names[(week_start + 1):7], names[1:week_start])
  } else {
    names
  }
}

## FIXME: Remove export. This is an internal function and has very
## confusing semantics. It works by assuming that 1 = Sunday always.
## https://github.com/tidyverse/lubridate/issues/1025
#' @export
wday.numeric <- function(x, label = FALSE, abbr = TRUE,
                         week_start = getOption("lubridate.week.start", 7),
                         locale = Sys.getlocale("LC_TIME")) {
  start <- as_week_start(week_start)

  if (start != 7) {
    x <- 1 + (x + (6 - start)) %% 7
  }

  if (!label) {
    return(x)
  }

  names <- .get_locale_regs(locale)$wday_names
  labels <- if (abbr) names$abr else names$full
  ordered(x, levels = 1:7, labels = .shift_wday_names(labels, week_start = start))
}

#' @export
mday.default <- function(x) {
  as.POSIXlt(x, tz = tz(x))$mday
}

#' @export
mday.Period <- function(x) {
  slot(x, "day")
}

#' @rdname day
#' @export
qday <- function(x) {
  UseMethod("qday")
}

#' @export
qday.default <- function(x) {
  x <- as_date(x)
  as.integer(x - floor_date(x, "quarter")) + 1
}

#' @rdname day
#' @export
yday <- function(x) {
  UseMethod("yday")
}

#' @export
yday.default <- function(x) {
  as.POSIXlt(x, tz = tz(x))$yday + 1
}

#' @rdname day
#' @export
setGeneric("day<-",
  function (x, value) standardGeneric("day<-"),
  useAsDefault = function(x, value) {
    y <- update_datetime(as.POSIXct(x), days = value)
    reclass_date(y, x)
  }
)

#' @export
setMethod("day<-", "Duration", function(x, value) {
  x <- x + days(value - day(x))
})

#' @export
setMethod("day<-", signature("Period"), function(x, value) {
  slot(x, "day") <- value
  x
})

#' @export
setMethod("day<-", "Interval", function(x, value) {
  x <- x + days(value - day(x))
})

#' @export
setMethod("day<-", "POSIXt", function(x, value) {
  update_datetime(x, days = value)
})

#' @export
setMethod("day<-", "Date", function(x, value) {
  update_datetime(x, days = value)
})

#' @rdname day
#' @export
`mday<-` <- function(x, value) {
  day(x) <- value
  x
}

#' @rdname day
#' @export
`qday<-` <- function(x, value) standardGeneric("qday<-")

#' @rdname day
#' @export
setGeneric("qday<-", useAsDefault = function(x, value) {
  x <- x + days(value - qday(x))
})

#' @rdname day
#' @export
"wday<-" <- function(x, week_start = getOption("lubridate.week.start", 7), value) {
  week_start <- as_week_start(week_start)
  if (is.character(value)) {
    value <- as_week_start(value)
    update(x, wdays = value, week_start = 1)
  } else {
    update(x, wdays = value, week_start = week_start)
  }
}

#' @rdname day
#' @export
"yday<-" <- function(x, value) {
  update(x, ydays = value)
}

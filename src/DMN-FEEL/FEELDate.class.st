"
I am a day of the calendar, without a time zone. My year goes from -999999999 to 999999999.

	(FEELDate year: 2026 month: 12 day: 25) asDate.
	Date today asFEELValue
"
Class {
	#name : 'FEELDate',
	#superclass : 'FEELValue',
	#instVars : [
		'year',
		'month',
		'day'
	],
	#category : 'DMN-FEEL-Values',
	#package : 'DMN-FEEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
FEELDate class >> daysInMonth: month year: year [

	(month = 2 and: [ self isLeapYear: year ]) ifTrue: [ ^ 29 ].
	^ #( 31 28 31 30 31 30 31 31 30 31 30 31 ) at: month
]

{ #category : 'instance creation' }
FEELDate class >> daysSinceEpoch: days [
	"Answer the day that comes so many days after 1970-01-01."

	| shifted era dayOfEra yearOfEra dayOfYear shiftedMonth month |
	shifted := days + 719468.
	era := shifted // 146097.
	dayOfEra := shifted \\ 146097.
	yearOfEra := dayOfEra - (dayOfEra // 1460) + (dayOfEra // 36524) - (dayOfEra // 146096) // 365.
	dayOfYear := dayOfEra - (365 * yearOfEra + (yearOfEra // 4) - (yearOfEra // 100)).
	shiftedMonth := 5 * dayOfYear + 2 // 153.
	month := shiftedMonth < 10
		         ifTrue: [ shiftedMonth + 3 ]
		         ifFalse: [ shiftedMonth - 9 ].
	^ self
		  year: yearOfEra + (era * 400) + (month <= 2
				   ifTrue: [ 1 ]
				   ifFalse: [ 0 ])
		  month: month
		  day: dayOfYear - (153 * shiftedMonth + 2 // 5) + 1
]

{ #category : 'instance creation' }
FEELDate class >> isLeapYear: year [

	^ year \\ 4 = 0 and: [ year \\ 100 ~= 0 or: [ year \\ 400 = 0 ] ]
]

{ #category : 'instance creation' }
FEELDate class >> isValidYear: year month: month day: day [

	^ year abs <= self maximumYear and: [
		  (month between: 1 and: 12) and: [ day between: 1 and: (self daysInMonth: month year: year) ] ]
]

{ #category : 'instance creation' }
FEELDate class >> maximumYear [

	^ 999999999
]

{ #category : 'instance creation' }
FEELDate class >> today [

	^ Date today asFEELValue
]

{ #category : 'instance creation' }
FEELDate class >> year: year month: month day: day [
	"Signal a FEELFailure when the calendar has no such day."

	(self isValidYear: year month: month day: day) ifFalse: [
			FEELFailure signal: ('There is no day {1}-{2}-{3}' format: {
						 year.
						 month.
						 day }) ].
	^ self basicNew setYear: year month: month day: day
]

{ #category : 'comparing' }
FEELDate >> = anObject [

	^ self class = anObject class and: [ self daysSinceEpoch = anObject daysSinceEpoch ]
]

{ #category : 'arithmetic' }
FEELDate >> addDays: anInteger [

	^ self class daysSinceEpoch: self daysSinceEpoch + anInteger
]

{ #category : 'arithmetic' }
FEELDate >> addMonths: anInteger [
	"The last day of the month is taken where the month is too short."

	| months newYear newMonth |
	months := year * 12 + month - 1 + anInteger.
	newYear := months // 12.
	newMonth := months \\ 12 + 1.
	^ self class year: newYear month: newMonth day: (day min: (self class daysInMonth: newMonth year: newYear))
]

{ #category : 'converting' }
FEELDate >> asDate [

	^ Date year: year month: month day: day
]

{ #category : 'converting' }
FEELDate >> asFEELDate [

	^ self
]

{ #category : 'converting' }
FEELDate >> atMidnight [
	"Answer the start of the day in UTC, as FEEL does where it needs a date and time."

	^ FEELDateAndTime date: self time: FEELTime midnightUTC
]

{ #category : 'accessing' }
FEELDate >> day [

	^ day
]

{ #category : 'accessing' }
FEELDate >> dayOfWeek [
	"1 is Monday and 7 is Sunday."

	^ self daysSinceEpoch + 3 \\ 7 + 1
]

{ #category : 'accessing' }
FEELDate >> dayOfYear [

	^ self daysSinceEpoch - (self class year: year month: 1 day: 1) daysSinceEpoch + 1
]

{ #category : 'accessing' }
FEELDate >> daysSinceEpoch [

	| shiftedYear era yearOfEra dayOfYear |
	shiftedYear := month <= 2
		               ifTrue: [ year - 1 ]
		               ifFalse: [ year ].
	era := shiftedYear // 400.
	yearOfEra := shiftedYear \\ 400.
	dayOfYear := 153 * (month + (month > 2
		               ifTrue: [ -3 ]
		               ifFalse: [ 9 ])) + 2 // 5 + day - 1.
	^ era * 146097 + (yearOfEra * 365 + (yearOfEra // 4) - (yearOfEra // 100) + dayOfYear) - 719468
]

{ #category : 'printing' }
FEELDate >> feelPrintOn: aStream [

	year < 0 ifTrue: [ aStream nextPut: $- ].
	aStream nextPutAll: (year abs printPaddedWith: $0 to: 4).
	aStream nextPut: $-.
	aStream nextPutAll: (month printPaddedWith: $0 to: 2).
	aStream nextPut: $-.
	aStream nextPutAll: (day printPaddedWith: $0 to: 2)
]

{ #category : 'accessing' }
FEELDate >> feelType [

	^ FEELType date
]

{ #category : 'comparing' }
FEELDate >> hash [

	^ self daysSinceEpoch hash
]

{ #category : 'accessing' }
FEELDate >> month [

	^ month
]

{ #category : 'initialization' }
FEELDate >> setYear: aYear month: aMonth day: aDay [

	year := aYear.
	month := aMonth.
	day := aDay
]

{ #category : 'accessing' }
FEELDate >> weekOfYear [
	"The week of ISO 8601: a week starts on Monday, and week 1 holds the first Thursday of the year."

	| thursday firstOfYear |
	thursday := self daysSinceEpoch - self dayOfWeek + 4.
	firstOfYear := self class year: (self class daysSinceEpoch: thursday) year month: 1 day: 1.
	^ thursday - firstOfYear daysSinceEpoch // 7 + 1
]

{ #category : 'accessing' }
FEELDate >> year [

	^ year
]

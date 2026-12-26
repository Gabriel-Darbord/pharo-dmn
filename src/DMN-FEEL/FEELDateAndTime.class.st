"
I am a FEELDate and a FEELTime together. Two of me with a time zone are compared as points in time.

	(FEELDateAndTime date: (FEELDate year: 2026 month: 12 day: 25) time: FEELTime midnight) asDateAndTime.
	DateAndTime now asFEELValue

Instance Variables
	date: a FEELDate
	time: a FEELTime, which knows my zone
	offset: the seconds between my clock and UTC, or nil when I am local. When a clock is set back, only this tells the first 02:30 of the day from the second one.
"
Class {
	#name : 'FEELDateAndTime',
	#superclass : 'FEELValue',
	#instVars : [
		'date',
		'time',
		'offset'
	],
	#category : 'DMN-FEEL-Values',
	#package : 'DMN-FEEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
FEELDateAndTime class >> date: aDate time: aTime [

	^ self basicNew setDate: aDate time: aTime
]

{ #category : 'instance creation' }
FEELDateAndTime class >> localNanoseconds: anInteger zone: aZone [
	"The integer counts from the start of 1970, on the clock of the zone."

	| day |
	day := 86400 * 1000000000.
	^ self date: (FEELDate daysSinceEpoch: anInteger // day) time: (FEELTime nanoseconds: anInteger \\ day zone: aZone)
]

{ #category : 'instance creation' }
FEELDateAndTime class >> now [

	^ DateAndTime now asFEELValue
]

{ #category : 'instance creation' }
FEELDateAndTime class >> utcNanoseconds: anInteger zone: aZone [
	"The integer counts from the start of 1970 in UTC."

	| offset |
	offset := aZone offsetAtUTC: anInteger // 1000000000.
	^ (self localNanoseconds: offset * 1000000000 + anInteger zone: aZone)
		  setOffset: offset;
		  yourself
]

{ #category : 'comparing' }
FEELDateAndTime >> = anObject [

	^ self class = anObject class and: [ date = anObject date and: [ time = anObject time ] ]
]

{ #category : 'arithmetic' }
FEELDateAndTime >> addMonths: anInteger [

	^ self class date: (date addMonths: anInteger) time: time
]

{ #category : 'arithmetic' }
FEELDateAndTime >> addNanoseconds: anInteger [

	^ self zone
		  ifNil: [ self class localNanoseconds: self localNanoseconds + anInteger zone: nil ]
		  ifNotNil: [ :zone | self class utcNanoseconds: self utcNanoseconds + anInteger zone: zone ]
]

{ #category : 'converting' }
FEELDateAndTime >> asDateAndTime [

	^ DateAndTime
		  year: date year
		  month: date month
		  day: date day
		  hour: time hour
		  minute: time minute
		  second: time second
		  nanoSecond: time nanosecond
		  offset: (Duration seconds: (self offset ifNil: [ 0 ]))
]

{ #category : 'converting' }
FEELDateAndTime >> asFEELDate [

	^ date
]

{ #category : 'converting' }
FEELDateAndTime >> atMidnight [

	^ self
]

{ #category : 'accessing' }
FEELDateAndTime >> date [

	^ date
]

{ #category : 'accessing' }
FEELDateAndTime >> day [

	^ date day
]

{ #category : 'accessing' }
FEELDateAndTime >> dayOfWeek [

	^ date dayOfWeek
]

{ #category : 'printing' }
FEELDateAndTime >> feelPrintOn: aStream [

	date feelPrintOn: aStream.
	aStream nextPut: $T.
	time feelPrintOn: aStream
]

{ #category : 'accessing' }
FEELDateAndTime >> feelType [

	^ FEELType dateAndTime
]

{ #category : 'comparing' }
FEELDateAndTime >> hash [

	^ date hash bitXor: time hash
]

{ #category : 'accessing' }
FEELDateAndTime >> hour [

	^ time hour
]

{ #category : 'accessing' }
FEELDateAndTime >> localNanoseconds [
	"Count from the start of 1970, on the clock of my own zone."

	^ date daysSinceEpoch * 86400 * 1000000000 + time nanoseconds
]

{ #category : 'accessing' }
FEELDateAndTime >> minute [

	^ time minute
]

{ #category : 'accessing' }
FEELDateAndTime >> month [

	^ date month
]

{ #category : 'accessing' }
FEELDateAndTime >> offset [
	"The offset from UTC in seconds, or nil for a local date and time."

	^ offset ifNil: [ offset := self zone ifNotNil: [ :zone | zone offsetAtLocal: self localNanoseconds // 1000000000 ] ]
]

{ #category : 'accessing' }
FEELDateAndTime >> second [

	^ time second
]

{ #category : 'initialization' }
FEELDateAndTime >> setDate: aDate time: aTime [

	date := aDate.
	time := aTime
]

{ #category : 'initialization' }
FEELDateAndTime >> setOffset: anInteger [

	offset := anInteger
]

{ #category : 'accessing' }
FEELDateAndTime >> time [

	^ time
]

{ #category : 'accessing' }
FEELDateAndTime >> timeOffset [
	"The offset from UTC as a duration, or nil."

	^ self offset ifNotNil: [ :seconds | FEELDaysDuration seconds: seconds ]
]

{ #category : 'accessing' }
FEELDateAndTime >> timezone [

	^ self zone ifNotNil: [ :zone | zone feelName ]
]

{ #category : 'accessing' }
FEELDateAndTime >> utcNanoseconds [
	"Count from the start of 1970 in UTC. A local date and time counts as if it were in UTC."

	^ self localNanoseconds - ((self offset ifNil: [ 0 ]) * 1000000000)
]

{ #category : 'accessing' }
FEELDateAndTime >> year [

	^ date year
]

{ #category : 'accessing' }
FEELDateAndTime >> zone [

	^ time zone
]

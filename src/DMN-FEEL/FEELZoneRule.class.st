"
I say how the offset of a place changes each year, as the last line of a time zone file does, for example CET-1CEST,M3.5.0,M10.5.0/3.

	(FEELZoneRule fromString: 'CET-1CEST,M3.5.0,M10.5.0/3') offsetAtUTC: 0 ""3600""

Instance Variables
	standardOffset, summerOffset: seconds to the east of Greenwich
	summerStart, summerEnd: nil when there is no summer time, or an Array: the kind (M, J or 0), its numbers, and the seconds after midnight
"
Class {
	#name : 'FEELZoneRule',
	#superclass : 'Object',
	#instVars : [
		'standardOffset',
		'summerOffset',
		'summerStart',
		'summerEnd'
	],
	#category : 'DMN-FEEL-Values',
	#package : 'DMN-FEEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
FEELZoneRule class >> fromString: aString [
	"Answer nil for an empty text."

	^ aString isEmpty ifFalse: [ self new readFrom: aString readStream ]
]

{ #category : 'private' }
FEELZoneRule >> dayInMonth: month week: week weekday: weekday year: year [
	"Weekday 0 is Sunday. Week 5 is the last one of the month."

	| first day |
	first := FEELDate year: year month: month day: 1.
	day := weekday - first dayOfWeek \\ 7 + (week - 1 * 7) + 1.
	[ day > (FEELDate daysInMonth: month year: year) ] whileTrue: [ day := day - 7 ].
	^ first daysSinceEpoch + day - 1
]

{ #category : 'private' }
FEELZoneRule >> localSecondsOf: aDay in: year [

	| numbers first day |
	numbers := aDay second.
	first := FEELDate year: year month: 1 day: 1.
	day := aDay first
		       caseOf: {
				       ([ $M ] -> [
					        self
						        dayInMonth: numbers first
						        week: numbers second
						        weekday: numbers third
						        year: year ]).
				       ([ $J ] -> [
					        first daysSinceEpoch + numbers first - 1 + ((numbers first >= 60 and: [ FEELDate isLeapYear: year ])
						         ifTrue: [ 1 ]
						         ifFalse: [ 0 ]) ]) }
		       otherwise: [ first daysSinceEpoch + numbers first ].
	^ day * 86400 + aDay third
]

{ #category : 'accessing' }
FEELZoneRule >> offsetAtUTC: seconds [

	| year start end |
	summerStart ifNil: [ ^ standardOffset ].
	year := (FEELDate daysSinceEpoch: seconds // 86400) year.
	start := (self localSecondsOf: summerStart in: year) - standardOffset.
	end := (self localSecondsOf: summerEnd in: year) - summerOffset.
	^ (start < end
		   ifTrue: [ seconds >= start and: [ seconds < end ] ]
		   ifFalse: [ seconds >= start or: [ seconds < end ] ])
		  ifTrue: [ summerOffset ]
		  ifFalse: [ standardOffset ]
]

{ #category : 'private' }
FEELZoneRule >> readDayFrom: aStream [
	"Read a day such as M3.5.0/2, J60 or 59. The time is 2 o'clock when it is not written."

	| kind numbers |
	kind := aStream peek isLetter
		        ifTrue: [ aStream next ]
		        ifFalse: [ $0 ].
	numbers := OrderedCollection with: (self readIntegerFrom: aStream).
	[ aStream peekFor: $. ] whileTrue: [ numbers add: (self readIntegerFrom: aStream) ].
	^ {
		  kind.
		  numbers asArray.
		  ((aStream peekFor: $/)
			   ifTrue: [ self readSecondsFrom: aStream ]
			   ifFalse: [ 7200 ]) }
]

{ #category : 'initialization' }
FEELZoneRule >> readFrom: aStream [
	"The offsets of the text count to the west, and mine to the east."

	self skipNameOn: aStream.
	standardOffset := (self readSecondsFrom: aStream) negated.
	aStream atEnd ifTrue: [ ^ self ].
	self skipNameOn: aStream.
	summerOffset := (aStream atEnd or: [ aStream peek = $, ])
		                ifTrue: [ standardOffset + 3600 ]
		                ifFalse: [ (self readSecondsFrom: aStream) negated ].
	aStream next.
	summerStart := self readDayFrom: aStream.
	aStream next.
	summerEnd := self readDayFrom: aStream
]

{ #category : 'private' }
FEELZoneRule >> readIntegerFrom: aStream [

	| value |
	value := 0.
	[ aStream atEnd not and: [ aStream peek isDigit ] ] whileTrue: [ value := value * 10 + aStream next digitValue ].
	^ value
]

{ #category : 'private' }
FEELZoneRule >> readSecondsFrom: aStream [
	"Read a time such as -3, 5:30 or 26:00:00."

	| sign seconds unit |
	sign := (aStream peekFor: $-)
		        ifTrue: [ -1 ]
		        ifFalse: [
				        aStream peekFor: $+.
				        1 ].
	unit := 3600.
	seconds := (self readIntegerFrom: aStream) * unit.
	[ aStream peekFor: $: ] whileTrue: [
			unit := unit // 60.
			seconds := seconds + ((self readIntegerFrom: aStream) * unit) ].
	^ sign * seconds
]

{ #category : 'private' }
FEELZoneRule >> skipNameOn: aStream [

	(aStream peekFor: $<) ifTrue: [ ^ aStream upTo: $> ].
	[ aStream atEnd not and: [ aStream peek isLetter ] ] whileTrue: [ aStream next ]
]

"
I read dates, times and durations in the form that FEEL writes them. I signal a FEELFailure for a text that has another form.

	(FEELTemporalReader on: '2026-12-25T10:30:00@Europe/Paris') dateAndTime.
	(FEELTemporalReader on: 'P1Y2M') any
"
Class {
	#name : 'FEELTemporalReader',
	#superclass : 'Object',
	#instVars : [
		'source',
		'stream'
	],
	#category : 'DMN-FEEL-Values',
	#package : 'DMN-FEEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
FEELTemporalReader class >> on: aString [

	^ self new setSource: aString
]

{ #category : 'reading' }
FEELTemporalReader >> any [
	"Read whatever stands after the sign @ in an expression. The name of a time zone may hold a T too."

	(source beginsWith: 'P') | (source beginsWith: '-P') ifTrue: [ ^ self duration ].
	(source size > 2 and: [ (source at: 3) = $: ]) ifTrue: [ ^ self time ].
	^ (source includes: $T)
		  ifTrue: [ self dateAndTime ]
		  ifFalse: [ self date ]
]

{ #category : 'reading' }
FEELTemporalReader >> date [

	^ self whole: [ self readDate ]
]

{ #category : 'reading' }
FEELTemporalReader >> dateAndTime [
	"A date alone means the start of the day."

	^ self whole: [
		  | date |
		  date := self readDate.
		  (stream peekFor: $T)
			  ifTrue: [ self readTimeAfter: date ]
			  ifFalse: [ FEELDateAndTime date: date time: FEELTime midnight ] ]
]

{ #category : 'reading' }
FEELTemporalReader >> duration [

	^ self whole: [ self readDuration ]
]

{ #category : 'private' }
FEELTemporalReader >> fail [

	^ FEELFailure signal: ('{1} is no date, time or duration' format: { (FEELType shortTextOf: source) })
]

{ #category : 'private' }
FEELTemporalReader >> nanosecondsOf: datePart and: timePart [

	| hours seconds |
	hours := (datePart at: $D ifAbsent: [ 0 ]) * 24 + (timePart at: $H ifAbsent: [ 0 ]).
	seconds := hours * 60 + (timePart at: $M ifAbsent: [ 0 ]) * 60 + (timePart at: $S ifAbsent: [ 0 ]).
	^ (seconds * 1000000000) truncated
]

{ #category : 'private' }
FEELTemporalReader >> readDate [
	"A year has four digits. It may have more, and then no zero in front."

	| isNegative year month |
	isNegative := stream peekFor: $-.
	year := self readDigits.
	(year size < 4 or: [ year size > 9 or: [ year size > 4 and: [ year first = $0 ] ] ]) ifTrue: [ self fail ].
	self skip: $-.
	month := self readDigits: 2.
	self skip: $-.
	^ FEELDate
		  year: (isNegative
				   ifTrue: [ year asInteger negated ]
				   ifFalse: [ year asInteger ])
		  month: month
		  day: (self readDigits: 2)
]

{ #category : 'private' }
FEELTemporalReader >> readDigits [

	^ String streamContents: [ :digits |
		  [ stream atEnd not and: [ stream peek between: $0 and: $9 ] ] whileTrue: [ digits nextPut: stream next ] ]
]

{ #category : 'private' }
FEELTemporalReader >> readDigits: anInteger [
	"Read a number of exactly so many digits."

	| digits |
	digits := self readDigits.
	^ digits size = anInteger
		  ifTrue: [ digits asInteger ]
		  ifFalse: [ self fail ]
]

{ #category : 'private' }
FEELTemporalReader >> readDuration [
	"Years and months give one kind of duration, days and times the other. A text with both is wrong."

	| isNegative datePart timePart hasTime months |
	isNegative := stream peekFor: $-.
	self skip: $P.
	datePart := self readUnits: 'YMD'.
	hasTime := stream peekFor: $T.
	timePart := hasTime
		            ifTrue: [ self readUnits: 'HMS' ]
		            ifFalse: [ Dictionary new ].
	(datePart isEmpty and: [ timePart isEmpty ]) | (hasTime and: [ timePart isEmpty ]) ifTrue: [ self fail ].
	((datePart includesKey: $Y) or: [ datePart includesKey: $M ]) ifFalse: [
			^ FEELDaysDuration nanoseconds: (self nanosecondsOf: datePart and: timePart) * (isNegative
					   ifTrue: [ -1 ]
					   ifFalse: [ 1 ]) ].
	((datePart includesKey: $D) or: [ hasTime ]) ifTrue: [ self fail ].
	months := (datePart at: $Y ifAbsent: [ 0 ]) * 12 + (datePart at: $M ifAbsent: [ 0 ]).
	^ FEELMonthsDuration months: (isNegative
			   ifTrue: [ months negated ]
			   ifFalse: [ months ])
]

{ #category : 'private' }
FEELTemporalReader >> readFraction [

	| digits |
	(stream peekFor: $.) ifFalse: [ ^ 0 ].
	digits := self readDigits.
	digits isEmpty ifTrue: [ self fail ].
	digits size > 1000 ifTrue: [ self fail ].
	^ digits asInteger / (10 raisedTo: digits size)
]

{ #category : 'private' }
FEELTemporalReader >> readPartBelow: anInteger [

	| value |
	value := self readDigits: 2.
	^ value < anInteger
		  ifTrue: [ value ]
		  ifFalse: [ self fail ]
]

{ #category : 'private' }
FEELTemporalReader >> readTime [

	^ self readTimeWithHour: (self readDigits: 2)
]

{ #category : 'private' }
FEELTemporalReader >> readTimeAfter: aFEELDate [
	"The time 24:00:00 is the end of the day, and so the start of the next one."

	| hour time |
	hour := self readDigits: 2.
	hour = 24 ifFalse: [ ^ FEELDateAndTime date: aFEELDate time: (self readTimeWithHour: hour) ].
	time := self readTimeWithHour: 0.
	time nanoseconds = 0 ifFalse: [ self fail ].
	^ FEELDateAndTime date: (aFEELDate addDays: 1) time: time
]

{ #category : 'private' }
FEELTemporalReader >> readTimeWithHour: anInteger [

	| minute second |
	self skip: $:.
	minute := self readDigits: 2.
	self skip: $:.
	second := (self readDigits: 2) + self readFraction.
	^ FEELTime
		  hour: anInteger
		  minute: minute
		  second: second
		  zone: self readZone
]

{ #category : 'private' }
FEELTemporalReader >> readUnits: letters [
	"Read numbers that end with one of the letters, in the order of the letters."

	| units position |
	units := Dictionary new.
	position := 0.
	[ stream atEnd or: [ stream peek = $T ] ] whileFalse: [
			| digits value index |
			digits := self readDigits.
			(digits isEmpty or: [ digits size > 30 ]) ifTrue: [ self fail ].
			value := digits asInteger.
			(stream peekFor: $.) ifTrue: [
					digits := self readDigits.
					(stream peek = $S and: [ digits size < 1000 ]) ifFalse: [ self fail ].
					digits isEmpty ifFalse: [ value := value + (digits asInteger / (10 raisedTo: digits size)) ] ].
			index := stream atEnd
				         ifTrue: [ 0 ]
				         ifFalse: [ letters indexOf: stream next ].
			index > position ifFalse: [ self fail ].
			units at: (letters at: index) put: value.
			position := index ].
	^ units
]

{ #category : 'private' }
FEELTemporalReader >> readZone [

	| sign seconds |
	stream atEnd ifTrue: [ ^ nil ].
	(stream peekFor: $Z) ifTrue: [ ^ FEELZone utc ].
	(stream peekFor: $@) ifTrue: [ ^ FEELZone named: stream upToEnd ].
	sign := (stream peekFor: $+)
		        ifTrue: [ 1 ]
		        ifFalse: [
				        self skip: $-.
				        -1 ].
	seconds := (self readDigits: 2) * 3600.
	self skip: $:.
	seconds := seconds + ((self readPartBelow: 60) * 60).
	(stream peekFor: $:) ifTrue: [ seconds := seconds + (self readPartBelow: 60) ].
	seconds > FEELZone greatestOffset ifTrue: [ self fail ].
	^ FEELZone offset: sign * seconds
]

{ #category : 'initialization' }
FEELTemporalReader >> setSource: aString [

	source := aString.
	stream := aString readStream
]

{ #category : 'private' }
FEELTemporalReader >> skip: aCharacter [

	(stream peekFor: aCharacter) ifFalse: [ self fail ]
]

{ #category : 'reading' }
FEELTemporalReader >> time [

	^ self whole: [ self readTime ]
]

{ #category : 'private' }
FEELTemporalReader >> whole: aBlock [
	"Nothing may stand after the value."

	| value |
	value := aBlock value.
	stream atEnd ifFalse: [ self fail ].
	^ value
]

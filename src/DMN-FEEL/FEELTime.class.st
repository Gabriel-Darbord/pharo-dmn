"
I am a time of the day, with a time zone or without one.

	(FEELTime hour: 10 minute: 30 second: 0) printString ""'10:30:00'""

Instance Variables
	nanoseconds: an Integer, since midnight
	zone: a FEELZone, or nil for a local time
"
Class {
	#name : 'FEELTime',
	#superclass : 'FEELValue',
	#instVars : [
		'nanoseconds',
		'zone'
	],
	#category : 'DMN-FEEL-Values',
	#package : 'DMN-FEEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
FEELTime class >> hour: hour minute: minute second: second [

	^ self
		  hour: hour
		  minute: minute
		  second: second
		  zone: nil
]

{ #category : 'instance creation' }
FEELTime class >> hour: hour minute: minute second: second zone: aZone [
	"The second may have a fraction, of nine digits at most. Signal a FEELFailure when the day has no such time."

	((hour between: 0 and: 23) and: [ (minute between: 0 and: 59) and: [ second >= 0 and: [ second < 60 ] ] ]) ifFalse: [
			FEELFailure signal: ('There is no time {1}:{2}:{3}' format: {
						 hour.
						 minute.
						 second }) ].
	^ self nanoseconds: hour * 3600 + (minute * 60) * 1000000000 + (second * 1000000000) truncated zone: aZone
]

{ #category : 'instance creation' }
FEELTime class >> midnight [

	^ self nanoseconds: 0 zone: nil
]

{ #category : 'instance creation' }
FEELTime class >> midnightUTC [

	^ self nanoseconds: 0 zone: FEELZone utc
]

{ #category : 'instance creation' }
FEELTime class >> nanoseconds: anInteger zone: aZone [
	"The integer counts from midnight. The zone is nil for a local time."

	^ self basicNew setNanoseconds: anInteger zone: aZone
]

{ #category : 'comparing' }
FEELTime >> = anObject [

	^ self class = anObject class and: [ nanoseconds = anObject nanoseconds and: [ zone = anObject zone ] ]
]

{ #category : 'arithmetic' }
FEELTime >> addNanoseconds: anInteger [
	"A time turns round at midnight."

	^ self class nanoseconds: nanoseconds + anInteger \\ (86400 * 1000000000) zone: zone
]

{ #category : 'converting' }
FEELTime >> asTime [

	^ Time seconds: self seconds nanoSeconds: self nanosecond
]

{ #category : 'printing' }
FEELTime >> feelPrintOn: aStream [

	aStream nextPutAll: (self hour printPaddedWith: $0 to: 2).
	aStream nextPut: $:.
	aStream nextPutAll: (self minute printPaddedWith: $0 to: 2).
	aStream nextPut: $:.
	aStream nextPutAll: (self second printPaddedWith: $0 to: 2).
	self printFractionOf: self nanosecond on: aStream.
	zone ifNotNil: [ zone feelPrintOn: aStream ]
]

{ #category : 'accessing' }
FEELTime >> feelType [

	^ FEELType time
]

{ #category : 'comparing' }
FEELTime >> hash [

	^ nanoseconds hash bitXor: zone hash
]

{ #category : 'accessing' }
FEELTime >> hour [

	^ self seconds // 3600
]

{ #category : 'accessing' }
FEELTime >> minute [

	^ self seconds // 60 \\ 60
]

{ #category : 'accessing' }
FEELTime >> nanosecond [
	"The part of the second after the point."

	^ nanoseconds \\ 1000000000
]

{ #category : 'accessing' }
FEELTime >> nanoseconds [

	^ nanoseconds
]

{ #category : 'accessing' }
FEELTime >> offset [
	"The offset from UTC in seconds, or nil for a local time. A place has the offset of today, because its offset depends on the date."

	^ zone ifNotNil: [ zone offsetAtLocal: FEELDate today daysSinceEpoch * 86400 + self seconds ]
]

{ #category : 'printing' }
FEELTime >> printFractionOf: nanosecond on: aStream [

	| digits |
	nanosecond = 0 ifTrue: [ ^ self ].
	digits := nanosecond printPaddedWith: $0 to: 9.
	aStream nextPut: $..
	aStream nextPutAll: (digits trimRight: [ :each | each = $0 ])
]

{ #category : 'accessing' }
FEELTime >> second [

	^ self seconds \\ 60
]

{ #category : 'accessing' }
FEELTime >> seconds [
	"The whole seconds since midnight."

	^ nanoseconds // 1000000000
]

{ #category : 'initialization' }
FEELTime >> setNanoseconds: anInteger zone: aZone [

	nanoseconds := anInteger.
	zone := aZone
]

{ #category : 'accessing' }
FEELTime >> timeOffset [
	"The offset from UTC as a duration, or nil."

	^ self offset ifNotNil: [ :seconds | FEELDaysDuration seconds: seconds ]
]

{ #category : 'accessing' }
FEELTime >> timezone [

	^ zone ifNotNil: [ zone feelName ]
]

{ #category : 'accessing' }
FEELTime >> utcNanoseconds [

	^ nanoseconds - ((self offset ifNil: [ 0 ]) * 1000000000)
]

{ #category : 'accessing' }
FEELTime >> zone [

	^ zone
]

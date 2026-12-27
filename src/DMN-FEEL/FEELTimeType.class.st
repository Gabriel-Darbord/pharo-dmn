"
I am the type of a FEELTime.

	FEELType time add: (FEELDaysDuration seconds: 60) to: FEELTime midnight ""00:01:00""
"
Class {
	#name : 'FEELTimeType',
	#superclass : 'FEELTemporalType',
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'analysis' }
FEELTimeType >> haveOrder: someValues [
	"A time without an offset is compared by its clock, and one with an offset by UTC. The two orders are the same when all offsets are."

	^ (someValues collect: [ :each | each offset ] as: Set) size <= 1
]

{ #category : 'analysis' }
FEELTimeType >> isLine [

	^ true
]

{ #category : 'analysis' }
FEELTimeType >> lastPlace [
	"The last second of the day."

	^ 86399
]

{ #category : 'private' }
FEELTimeType >> magnitudeOf: aValue beside: another [
	"A time without an offset takes that of the other, so their clocks are compared."

	^ aValue zone isNil = another zone isNil
		  ifTrue: [ self magnitudeOf: aValue ]
		  ifFalse: [ aValue nanoseconds ]
]

{ #category : 'private' }
FEELTimeType >> move: aValue byMonths: anInteger [

	^ self noResultOf: 'add' with: aValue and: (FEELMonthsDuration months: anInteger)
]

{ #category : 'accessing' }
FEELTimeType >> name [

	^ 'time'
]

{ #category : 'analysis' }
FEELTimeType >> placeOf: aValue [

	^ aValue seconds
]

{ #category : 'analysis' }
FEELTimeType >> placeStep [
	"An hour."

	^ 3600
]

{ #category : 'accessing' }
FEELTimeType >> properties [

	^ #( 'hour' #hour 'minute' #minute 'second' #second 'time offset' #timeOffset 'timezone' #timezone )
]

{ #category : 'operations' }
FEELTimeType >> subtract: left minus: right [

	(self includes: right) ifFalse: [ ^ super subtract: left minus: right ].
	^ FEELDaysDuration nanoseconds: (self magnitudeOf: left beside: right) - (self magnitudeOf: right beside: left)
]

{ #category : 'analysis' }
FEELTimeType >> valueAfter: aValue [
	"After the last second of the day come only times with an offset further to the west."

	| latest |
	aValue seconds < self lastPlace ifTrue: [ ^ self valueAt: (aValue seconds + self placeStep min: self lastPlace) like: aValue ].
	aValue zone ifNil: [ ^ nil ].
	latest := FEELTime nanoseconds: self lastPlace * 1000000000 zone: (FEELZone offset: FEELZone greatestOffset negated).
	^ (self is: aValue lessThan: latest) ifTrue: [ latest ]
]

{ #category : 'analysis' }
FEELTimeType >> valueAt: anInteger like: aValue [

	^ FEELTime nanoseconds: anInteger * 1000000000 zone: (aValue ifNotNil: [ aValue zone ])
]

{ #category : 'analysis' }
FEELTimeType >> valueBefore: aValue [
	"Before midnight come only times with an offset further to the east."

	| earliest |
	aValue seconds > 0 ifTrue: [ ^ self valueAt: (aValue seconds - self placeStep max: 0) like: aValue ].
	aValue zone ifNil: [ ^ nil ].
	earliest := FEELTime nanoseconds: 0 zone: (FEELZone offset: FEELZone greatestOffset).
	^ (self is: earliest lessThan: aValue) ifTrue: [ earliest ]
]

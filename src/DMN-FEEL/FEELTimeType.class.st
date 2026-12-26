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
FEELTimeType >> isLine [

	^ true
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

	^ aValue nanoseconds
]

{ #category : 'analysis' }
FEELTimeType >> placeStep [
	"An hour."

	^ 3600 * 1000000000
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

	| last |
	last := 86400 * 1000000000 - 1.
	aValue nanoseconds = last ifTrue: [ ^ nil ].
	^ self valueAt: (aValue nanoseconds + self placeStep min: last) like: aValue
]

{ #category : 'analysis' }
FEELTimeType >> valueAt: anInteger like: aValue [

	^ FEELTime nanoseconds: anInteger zone: (aValue ifNotNil: [ aValue zone ])
]

{ #category : 'analysis' }
FEELTimeType >> valueBefore: aValue [
	"The day starts at midnight."

	aValue nanoseconds = 0 ifTrue: [ ^ nil ].
	^ self valueAt: (aValue nanoseconds - self placeStep max: 0) like: aValue
]

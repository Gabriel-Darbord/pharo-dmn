"
I am the type of a FEELDateAndTime.

	FEELType dateAndTime coerce: FEELDate today ""midnight of today, in UTC""
"
Class {
	#name : 'FEELDateAndTimeType',
	#superclass : 'FEELTemporalType',
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'converting' }
FEELDateAndTimeType >> coerce: aValue in: aFEELRun [
	"A date stands for its midnight in UTC."

	^ (FEELType date includes: aValue)
		  ifTrue: [ aValue atMidnight ]
		  ifFalse: [ super coerce: aValue in: aFEELRun ]
]

{ #category : 'converting' }
FEELDateAndTimeType >> coerceElement: aValue in: aFEELRun [

	^ (FEELType date includes: aValue)
		  ifTrue: [ aValue atMidnight ]
		  ifFalse: [ super coerceElement: aValue in: aFEELRun ]
]

{ #category : 'testing' }
FEELDateAndTimeType >> isComparable: aValue with: another [
	"A date stands for its midnight in UTC."

	(FEELType date includes: another) ifTrue: [ ^ aValue zone isNotNil ].
	^ (self includes: another) and: [ aValue zone isNil = another zone isNil ]
]

{ #category : 'analysis' }
FEELDateAndTimeType >> isLine [

	^ true
]

{ #category : 'private' }
FEELDateAndTimeType >> magnitudeOf: aValue beside: another [
	"A date and time without an offset takes that of the other, so their clocks are compared."

	^ aValue zone isNil = another zone isNil
		  ifTrue: [ self magnitudeOf: aValue ]
		  ifFalse: [ aValue localNanoseconds ]
]

{ #category : 'accessing' }
FEELDateAndTimeType >> name [

	^ 'date and time'
]

{ #category : 'analysis' }
FEELDateAndTimeType >> placeOf: aValue [

	^ aValue date daysSinceEpoch * 86400 * 1000000000 + aValue time nanoseconds
]

{ #category : 'analysis' }
FEELDateAndTimeType >> placeStep [
	"A day."

	^ 86400 * 1000000000
]

{ #category : 'accessing' }
FEELDateAndTimeType >> properties [

	^ #( 'year' #year 'month' #month 'day' #day 'weekday' #dayOfWeek 'hour' #hour 'minute' #minute 'second' #second 'time offset'
	     #timeOffset 'timezone' #timezone )
]

{ #category : 'analysis' }
FEELDateAndTimeType >> valueAt: anInteger like: aValue [

	^ [ FEELDateAndTime localNanoseconds: anInteger zone: (aValue ifNotNil: [ aValue time zone ]) ]
		  on: FEELFailure
		  do: [ nil ]
]

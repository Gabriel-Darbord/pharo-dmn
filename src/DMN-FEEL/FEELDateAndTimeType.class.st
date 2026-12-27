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

{ #category : 'analysis' }
FEELDateAndTimeType >> haveOrder: someValues [
	"A value without an offset is compared by its clock, and one with an offset by UTC. The two orders must be the same."

	| sorted |
	(someValues allSatisfy: [ :each | each zone isNil ]) ifTrue: [ ^ true ].
	(someValues anySatisfy: [ :each | each zone isNil ]) ifTrue: [ ^ false ].
	sorted := someValues asArray sorted: [ :a :b | a utcNanoseconds <= b utcNanoseconds ].
	^ (2 to: sorted size) allSatisfy: [ :index |
			  | clocks |
			  clocks := {
				            (sorted at: index - 1).
				            (sorted at: index) } collect: [ :each | each localNanoseconds // 1000000000 ].
			  (self is: (sorted at: index - 1) equalTo: (sorted at: index))
				  ifTrue: [ clocks first = clocks second ]
				  ifFalse: [ clocks first < clocks second ] ]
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

	^ aValue utcNanoseconds // 1000000000
]

{ #category : 'analysis' }
FEELDateAndTimeType >> placeStep [
	"A day."

	^ 86400
]

{ #category : 'accessing' }
FEELDateAndTimeType >> properties [

	^ #( 'year' #year 'month' #month 'day' #day 'weekday' #dayOfWeek 'hour' #hour 'minute' #minute 'second' #second 'time offset'
	     #timeOffset 'timezone' #timezone )
]

{ #category : 'analysis' }
FEELDateAndTimeType >> valueAt: anInteger like: aValue [

	^ [
		  (aValue ifNotNil: [ aValue zone ])
			  ifNil: [ FEELDateAndTime localNanoseconds: anInteger * 1000000000 zone: nil ]
			  ifNotNil: [ :zone | FEELDateAndTime utcNanoseconds: anInteger * 1000000000 zone: zone ] ]
		  on: FEELFailure
		  do: [ nil ]
]

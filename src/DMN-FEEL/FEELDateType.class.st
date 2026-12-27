"
I am the type of a FEELDate.

	FEELType date add: (FEELMonthsDuration months: 1) to: FEELDate today
"
Class {
	#name : 'FEELDateType',
	#superclass : 'FEELTemporalType',
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'testing' }
FEELDateType >> isComparable: aValue with: another [

	^ (self includes: another) or: [ (FEELType dateAndTime includes: another) and: [ another zone isNotNil ] ]
]

{ #category : 'analysis' }
FEELDateType >> isLine [

	^ true
]

{ #category : 'private' }
FEELDateType >> magnitudeOf: aValue [

	^ aValue daysSinceEpoch * 86400 * 1000000000
]

{ #category : 'private' }
FEELDateType >> move: aValue byNanoseconds: anInteger [
	"The hours of a duration may lead to the day before, or not count at all."

	^ (aValue atMidnight addNanoseconds: anInteger) date
]

{ #category : 'accessing' }
FEELDateType >> name [

	^ 'date'
]

{ #category : 'analysis' }
FEELDateType >> placeOf: aValue [

	^ aValue daysSinceEpoch
]

{ #category : 'accessing' }
FEELDateType >> properties [

	^ #( 'year' #year 'month' #month 'day' #day 'weekday' #dayOfWeek )
]

{ #category : 'analysis' }
FEELDateType >> valueAt: anInteger like: aValue [

	^ [ FEELDate daysSinceEpoch: anInteger ]
		  on: FEELFailure
		  do: [ nil ]
]

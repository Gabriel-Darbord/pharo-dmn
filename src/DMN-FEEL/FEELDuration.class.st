"
I am the superclass of the two durations of FEEL. They cannot be compared with each other, because a month has no fixed number of days.

	FEELDaysDuration days: 2.
	FEELMonthsDuration months: 14

Instance Variables
	amount: an Integer, in the unit of the subclass
"
Class {
	#name : 'FEELDuration',
	#superclass : 'FEELValue',
	#instVars : [
		'amount'
	],
	#category : 'DMN-FEEL-Values',
	#package : 'DMN-FEEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
FEELDuration class >> amount: anInteger [

	^ self basicNew setAmount: anInteger
]

{ #category : 'comparing' }
FEELDuration >> = anObject [

	^ self class = anObject class and: [ amount = anObject amount ]
]

{ #category : 'arithmetic' }
FEELDuration >> abs [

	^ self class amount: amount abs
]

{ #category : 'accessing' }
FEELDuration >> amount [

	^ amount
]

{ #category : 'comparing' }
FEELDuration >> hash [

	^ amount hash
]

{ #category : 'initialization' }
FEELDuration >> setAmount: anInteger [

	amount := anInteger
]

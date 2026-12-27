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
FEELDuration class >> amount: aNumber [
	"Only the part before the point counts. Signal a FEELFailure for more digits than anybody needs: a duration that grows in a loop would fill the memory."

	(aNumber between: self greatestAmount negated and: self greatestAmount) ifFalse: [
		FEELFailure signal: 'The duration is too long' ].
	^ self basicNew setAmount: aNumber truncated
]

{ #category : 'instance creation' }
FEELDuration class >> greatestAmount [
	"In nanoseconds, this is much longer than the time from the first to the last date."

	^ 10 raisedTo: 60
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

"
I am the superclass of the types of the two durations.

	FEELType daysDuration multiply: (FEELDaysDuration days: 2) by: 3 asDecimal ""P6D""
"
Class {
	#name : 'FEELDurationType',
	#superclass : 'FEELTemporalType',
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'operations' }
FEELDurationType >> add: left with: right [
	"A duration is added to a date or a time in both orders."

	(self includes: right) ifTrue: [ ^ left class amount: left amount + right amount ].
	^ (right feelType isDuration or: [ right feelType isTemporal not ])
		  ifTrue: [ self noResultOf: 'add' with: left and: right ]
		  ifFalse: [ right feelType add: right with: left ]
]

{ #category : 'operations' }
FEELDurationType >> divide: left by: right [
	"A duration divided by a duration is a number."

	(FEELType number includes: right) ifTrue: [ ^ left class amount: left amount asDecimal / right ].
	^ (self includes: right)
		  ifTrue: [ left amount asDecimal / right amount asDecimal ]
		  ifFalse: [ super divide: left by: right ]
]

{ #category : 'testing' }
FEELDurationType >> isDuration [

	^ true
]

{ #category : 'private' }
FEELDurationType >> magnitudeOf: aValue [

	^ aValue amount
]

{ #category : 'operations' }
FEELDurationType >> multiply: left by: right [

	^ (FEELType number includes: right)
		  ifTrue: [ left class amount: left amount asDecimal * right ]
		  ifFalse: [ super multiply: left by: right ]
]

{ #category : 'operations' }
FEELDurationType >> negate: aValue [

	^ aValue class amount: aValue amount negated
]

{ #category : 'private' }
FEELDurationType >> rankOf: aValue beside: another [
	"A duration is compared as it is: a part of a second is more than nothing."

	^ aValue amount
]

{ #category : 'operations' }
FEELDurationType >> subtract: left minus: right [

	^ (self includes: right)
		  ifTrue: [ left class amount: left amount - right amount ]
		  ifFalse: [ self noResultOf: 'subtract' with: left and: right ]
]

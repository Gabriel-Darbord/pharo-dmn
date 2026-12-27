"
I am the superclass of the types of dates, times and durations. My subclasses say which properties a value has.

	FEELType date property: 'year' of: FEELDate today ifAbsent: [ nil ]
"
Class {
	#name : 'FEELTemporalType',
	#superclass : 'FEELType',
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'operations' }
FEELTemporalType >> add: left with: right [

	(FEELType daysDuration includes: right) ifTrue: [ ^ self move: left byNanoseconds: right amount ].
	(FEELType monthsDuration includes: right) ifTrue: [ ^ self move: left byMonths: right amount ].
	^ super add: left with: right
]

{ #category : 'operations' }
FEELTemporalType >> is: aValue equalTo: another [

	^ (self rankOf: aValue beside: another) = (self rankOf: another beside: aValue)
]

{ #category : 'operations' }
FEELTemporalType >> is: aValue lessThan: another [

	^ (self rankOf: aValue beside: another) < (self rankOf: another beside: aValue)
]

{ #category : 'testing' }
FEELTemporalType >> isComparable: aValue with: another [
	"Say whether the time between the two values is known."

	^ self includes: another
]

{ #category : 'testing' }
FEELTemporalType >> isTemporal [

	^ true
]

{ #category : 'private' }
FEELTemporalType >> magnitudeOf: aValue [
	"Answer the number to compare the value by, in nanoseconds."

	^ aValue utcNanoseconds
]

{ #category : 'private' }
FEELTemporalType >> magnitudeOf: aValue beside: another [
	"Answer the number to compare the value by with another of my values."

	^ self magnitudeOf: aValue
]

{ #category : 'accessing' }
FEELTemporalType >> memberNames [

	^ self properties pairsCollect: [ :name :selector | name ]
]

{ #category : 'private' }
FEELTemporalType >> move: aValue byMonths: anInteger [

	^ aValue addMonths: anInteger
]

{ #category : 'private' }
FEELTemporalType >> move: aValue byNanoseconds: anInteger [

	^ aValue addNanoseconds: anInteger
]

{ #category : 'accessing' }
FEELTemporalType >> properties [
	"Answer an array with the name of each property, then the message that answers it."

	self subclassResponsibility
]

{ #category : 'accessing' }
FEELTemporalType >> property: aName of: aValue ifAbsent: aBlock [

	self properties pairsDo: [ :name :selector | name = aName ifTrue: [ ^ (aValue perform: selector) asFEELValue ] ].
	^ aBlock value
]

{ #category : 'private' }
FEELTemporalType >> rankOf: aValue beside: another [
	"Answer the number that stands for the value when it is compared. The parts of a second do not count in a date and a time: of two values that are equal, none is the smaller one."

	^ (self magnitudeOf: aValue beside: another) // 1000000000
]

{ #category : 'operations' }
FEELTemporalType >> subtract: left minus: right [

	right feelType isDuration ifTrue: [ ^ self add: left with: (right feelType negate: right) ].
	^ (self isComparable: left with: right)
		  ifTrue: [ FEELDaysDuration nanoseconds: (self magnitudeOf: left) - (right feelType magnitudeOf: right) ]
		  ifFalse: [ super subtract: left minus: right ]
]

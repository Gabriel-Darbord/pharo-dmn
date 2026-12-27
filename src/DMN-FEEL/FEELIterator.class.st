"
I am a part 'x in list' or 'x in 1..10' of a for, some or every.

	(FEELParser on: 'for x in 1..10 return x') expression iterators first

Instance Variables
	name: the name that takes each value
	domain: a FEELNode for the list, or for the first value
	last: a FEELNode for the last value, or nil where the domain is a list
"
Class {
	#name : 'FEELIterator',
	#superclass : 'FEELNode',
	#instVars : [
		'name',
		'domain',
		'last'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
FEELIterator >> children [

	^ last ifNil: [ { domain } ] ifNotNil: [
			  {
				  domain.
				  last } ]
]

{ #category : 'private' }
FEELIterator >> from: start to: end in: aFEELScope do: aBlock [
	"Go up or down by one, or by one day."

	| type isDown value one |
	type := start feelType.
	isDown := FEELType is: end lessThan: start.
	(isDown isNil or: [ type ~= FEELType number and: [ type ~= FEELType date ] ]) ifTrue: [
			FEELFailure signal: ('I cannot count from {1} to {2}' format: {
						 (FEELType shortTextOf: start).
						 (FEELType shortTextOf: end) }) ].
	one := type = FEELType date
		       ifTrue: [ FEELDaysDuration days: 1 ]
		       ifFalse: [ 1 asDecimal ].
	value := start.
	[
		isDown
			ifTrue: [ FEELType is: value lessThan: end ]
			ifFalse: [ FEELType is: end lessThan: value ] ] whileFalse: [
			aFEELScope run step.
			aBlock value: value.
			value := isDown
				         ifTrue: [ type subtract: value minus: one ]
				         ifFalse: [ type add: value with: one ] ]
]

{ #category : 'accessing' }
FEELIterator >> name [

	^ name
]

{ #category : 'private' }
FEELIterator >> range: aFEELRange in: aFEELScope do: aBlock [
	"An end that does not belong to the range is left out. A range goes up: only two ends without brackets can go down."

	(FEELType is: aFEELRange end lessThan: aFEELRange start) == true ifTrue: [
		FEELFailure signal: ('The range {1} is empty' format: { (FEELType shortTextOf: aFEELRange) }) ].
	self
		from: aFEELRange start
		to: aFEELRange end
		in: aFEELScope
		do: [ :each |
				(aFEELRange startIncluded or: [ (FEELType is: each sameAs: aFEELRange start) not ]) ifTrue: [
					(aFEELRange endIncluded or: [ (FEELType is: each sameAs: aFEELRange end) not ]) ifTrue: [ aBlock value: each ] ] ]
]

{ #category : 'initialization' }
FEELIterator >> setName: aName domain: aNode last: anotherNode [

	name := aName.
	domain := aNode.
	last := anotherNode
]

{ #category : 'accessing' }
FEELIterator >> staticType [
	"The type of the value that the name takes."

	^ domain staticType elementType
]

{ #category : 'enumerating' }
FEELIterator >> valuesIn: aFEELScope do: aBlock [

	| value |
	value := domain valueIn: aFEELScope.
	last ifNotNil: [
			^ self
				  from: value
				  to: (last valueIn: aFEELScope)
				  in: aFEELScope
				  do: aBlock ].
	value ifNil: [ FEELFailure signal: ('The values for {1} are null' format: { name }) ].
	(FEELRangeType default includes: value) ifTrue: [ ^ self range: value in: aFEELScope do: aBlock ].
	value feelType isList
		ifTrue: [ value do: aBlock ]
		ifFalse: [ aBlock value: value ]
]

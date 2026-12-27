"
I am a range such as [1..10), or a comparison with one value such as < 10.

	(FEEL evaluate: '[1..10)') includes: 10 asDecimal ""false""

Instance Variables
	start, end: the values at the ends, or nil for an end that is open
	startIncluded, endIncluded: whether the value at this end belongs to me
	operator: the comparison I was written with, such as '<', or nil for a range with two ends
"
Class {
	#name : 'FEELRange',
	#superclass : 'FEELValue',
	#instVars : [
		'start',
		'end',
		'startIncluded',
		'endIncluded',
		'operator'
	],
	#category : 'DMN-FEEL-Values',
	#package : 'DMN-FEEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
FEELRange class >> comparison: anOperator with: aValue [
	"The operator is one of = != < <= > >=."

	| isStart isEnd |
	isStart := #( '>' '>=' '=' ) includes: anOperator.
	isEnd := #( '<' '<=' '=' ) includes: anOperator.
	^ self new
		  setStart: (isStart ifTrue: [ aValue ])
		  included: (#( '>=' '=' ) includes: anOperator)
		  end: (isEnd | isStart not ifTrue: [ aValue ])
		  included: (#( '<=' '=' ) includes: anOperator)
		  operator: anOperator
]

{ #category : 'instance creation' }
FEELRange class >> from: start included: startIncluded to: end included: endIncluded [

	^ self new
		  setStart: start
		  included: startIncluded
		  end: end
		  included: endIncluded
		  operator: nil
]

{ #category : 'instance creation' }
FEELRange class >> from: start to: end [
	"Both ends belong to the range."

	^ self
		  from: start
		  included: true
		  to: end
		  included: true
]

{ #category : 'comparing' }
FEELRange >> = anObject [

	^ self class = anObject class and: [ self feelType is: self equalTo: anObject ]
]

{ #category : 'accessing' }
FEELRange >> end [

	^ end
]

{ #category : 'accessing' }
FEELRange >> endIncluded [

	^ endIncluded
]

{ #category : 'printing' }
FEELRange >> feelPrintOn: aStream [

	| value |
	FEELRun countSteps: 1.
	operator ifNotNil: [
			value := start ifNil: [ end ].
			aStream << $( << operator << $ .
			value feelType store: value on: aStream.
			^ aStream nextPut: $) ].
	aStream nextPut: (startIncluded
			 ifTrue: [ $[ ]
			 ifFalse: [ $( ]).
	start feelType store: start on: aStream.
	aStream nextPutAll: '..'.
	end feelType store: end on: aStream.
	aStream nextPut: (endIncluded
			 ifTrue: [ $] ]
			 ifFalse: [ $) ])
]

{ #category : 'accessing' }
FEELRange >> feelType [

	^ FEELRangeType default
]

{ #category : 'comparing' }
FEELRange >> hash [

	^ start hash bitXor: end hash
]

{ #category : 'testing' }
FEELRange >> includes: aValue [
	"Answer nil when the value and an end have no order, unless the other end excludes the value already."

	| afterStart beforeEnd |
	operator = '=' ifTrue: [ ^ FEELType is: aValue equalTo: start ].
	operator = '!=' ifTrue: [ ^ (FEELType is: aValue equalTo: end) ifNotNil: [ :equal | equal not ] ].
	afterStart := self isOpenStart or: [ self is: start before: aValue orEqual: startIncluded ].
	beforeEnd := self isOpenEnd or: [ self is: aValue before: end orEqual: endIncluded ].
	(afterStart == false or: [ beforeEnd == false ]) ifTrue: [ ^ false ].
	^ afterStart ifNotNil: [ beforeEnd ]
]

{ #category : 'private' }
FEELRange >> is: aValue before: another orEqual: aBoolean [

	| isLess |
	isLess := FEELType is: aValue lessThan: another.
	isLess ifNil: [ ^ nil ].
	^ isLess or: [ aBoolean and: [ FEELType is: aValue equalTo: another ] ]
]

{ #category : 'testing' }
FEELRange >> isOpenEnd [
	"Say whether every large value belongs to me."

	^ operator isNotNil and: [ end isNil ]
]

{ #category : 'testing' }
FEELRange >> isOpenStart [
	"Say whether every small value belongs to me."

	^ operator isNotNil and: [ start isNil ]
]

{ #category : 'accessing' }
FEELRange >> operator [

	^ operator
]

{ #category : 'initialization' }
FEELRange >> setStart: aValue included: startBoolean end: another included: endBoolean operator: aString [

	start := aValue.
	startIncluded := startBoolean.
	end := another.
	endIncluded := endBoolean.
	operator := aString
]

{ #category : 'accessing' }
FEELRange >> start [

	^ start
]

{ #category : 'accessing' }
FEELRange >> startIncluded [

	^ startIncluded
]

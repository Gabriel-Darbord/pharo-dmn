"
I am one of + - * / and **.

	(FEELParser on: '1 + 2') expression
"
Class {
	#name : 'FEELArithmeticNode',
	#superclass : 'FEELBinaryNode',
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'private' }
FEELArithmeticNode >> check: aValue in: aFEELScope [
	"Only a string can grow."

	^ aValue feelType = FEELType string
		  ifTrue: [ aFEELScope run written: aValue ]
		  ifFalse: [ aValue ]
]

{ #category : 'evaluating' }
FEELArithmeticNode >> evaluateIn: aFEELScope [

	| first second type |
	first := left valueIn: aFEELScope.
	second := right valueIn: aFEELScope.
	type := first feelType.
	operator = '+' ifTrue: [ ^ self check: (type add: first with: second) in: aFEELScope ].
	operator = '-' ifTrue: [ ^ type subtract: first minus: second ].
	operator = '*' ifTrue: [ ^ type multiply: first by: second ].
	operator = '/' ifTrue: [ ^ type divide: first by: second ].
	^ type raise: first to: second
]

{ #category : 'analysis' }
FEELArithmeticNode >> isConstant [

	^ self children allSatisfy: [ :each | each isConstant ]
]

{ #category : 'accessing' }
FEELArithmeticNode >> staticType [
	"The difference of two dates has another type than the dates, so only the types of the simple values are known. Ask each side once: a long sum is a deep tree."

	| type |
	type := left staticType.
	^ (type isLine and: [ type isTemporal not and: [ right staticType = type ] ])
		  ifTrue: [ type ]
		  ifFalse: [ FEELType any ]
]

"
I am a box for one of the words for, some and every.

Instance Variables
	kind: 'for', 'some' or 'every'
	variable: the name that takes each value
	domain: a DMNExpression with the values
	body: a DMNExpression, the result of for or the condition of the others
	node: the FEELIterationNode that does the work
"
Class {
	#name : 'DMNIteration',
	#superclass : 'DMNExpression',
	#instVars : [
		'kind',
		'variable',
		'domain',
		'body',
		'node'
	],
	#category : 'DMN-Expressions',
	#package : 'DMN',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
DMNIteration class >> kind [

	^ 'iterator'
]

{ #category : 'accessing' }
DMNIteration >> body [

	^ body
]

{ #category : 'enumerating' }
DMNIteration >> children [

	^ {
		  domain.
		  body }
]

{ #category : 'compiling' }
DMNIteration >> compilePartsWith: aDMNCompiler names: aFEELNames [

	| iterator names |
	domain compileWith: aDMNCompiler names: aFEELNames.
	iterator := FEELIterator new setName: variable domain: domain last: nil.
	names := self isFor
		         ifTrue: [ aFEELNames with: 'partial' type: FEELType list ]
		         ifFalse: [ aFEELNames ].
	body compileWith: aDMNCompiler names: (names with: variable type: iterator staticType).
	node := self isFor
		        ifTrue: [ FEELForNode new setIterators: { iterator } body: body ]
		        ifFalse: [
				        FEELQuantifiedNode new
					        setIsEvery: kind = 'every';
					        setIterators: { iterator } body: (DMNCondition on: body) ]
]

{ #category : 'accessing' }
DMNIteration >> domain [

	^ domain
]

{ #category : 'evaluating' }
DMNIteration >> evaluateIn: aFEELScope [

	^ node evaluateIn: aFEELScope
]

{ #category : 'testing' }
DMNIteration >> isFor [

	^ kind = 'for'
]

{ #category : 'accessing' }
DMNIteration >> kind [

	^ kind
]

{ #category : 'initialization' }
DMNIteration >> kind: aString variable: aName domain: aDMNExpression body: anotherDMNExpression [

	kind := aString.
	variable := aName.
	domain := self own: aDMNExpression.
	body := self own: anotherDMNExpression
]

{ #category : 'private' }
DMNIteration >> typeOfParts [

	^ node staticType
]

{ #category : 'accessing' }
DMNIteration >> variable [

	^ variable
]

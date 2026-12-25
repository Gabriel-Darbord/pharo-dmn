"
I am a box that keeps the elements of a list that pass a condition.

Instance Variables
	list: a DMNExpression
	condition: a DMNExpression. It sees each element as item, and the members of the element by their names
	node: the FEELFilterNode that does the work
"
Class {
	#name : 'DMNFilter',
	#superclass : 'DMNExpression',
	#instVars : [
		'list',
		'condition',
		'node'
	],
	#category : 'DMN-Expressions',
	#package : 'DMN',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
DMNFilter class >> kind [

	^ 'filter'
]

{ #category : 'enumerating' }
DMNFilter >> children [

	^ {
		  list.
		  condition }
]

{ #category : 'compiling' }
DMNFilter >> compilePartsWith: aDMNCompiler names: aFEELNames [

	list compileWith: aDMNCompiler names: aFEELNames.
	condition compileWith: aDMNCompiler names: (aFEELNames forElementsOf: list staticType)
]

{ #category : 'accessing' }
DMNFilter >> condition [

	^ condition
]

{ #category : 'evaluating' }
DMNFilter >> evaluateIn: aFEELScope [

	^ node evaluateIn: aFEELScope
]

{ #category : 'accessing' }
DMNFilter >> list [

	^ list
]

{ #category : 'initialization' }
DMNFilter >> list: aDMNExpression condition: anotherDMNExpression [

	list := self own: aDMNExpression.
	condition := self own: anotherDMNExpression.
	node := FEELFilterNode new setTarget: list condition: (DMNCondition orNumberOn: condition)
]

{ #category : 'private' }
DMNFilter >> typeOfParts [

	^ node staticType
]

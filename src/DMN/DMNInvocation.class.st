"
I am a box that calls a function and gives an expression for each parameter.

Instance Variables
	function: a DMNExpression whose value is the function
	bindings: an Array of DMNContextEntry
"
Class {
	#name : 'DMNInvocation',
	#superclass : 'DMNExpression',
	#instVars : [
		'function',
		'bindings'
	],
	#category : 'DMN-Expressions',
	#package : 'DMN',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
DMNInvocation class >> kind [

	^ 'invocation'
]

{ #category : 'accessing' }
DMNInvocation >> add: aDMNContextEntry [

	(bindings anySatisfy: [ :each | each name = aDMNContextEntry name ]) ifTrue: [
		self refuse: 'There are two arguments for ' , aDMNContextEntry name ].
	^ bindings add: (self own: aDMNContextEntry)
]

{ #category : 'accessing' }
DMNInvocation >> bindings [

	^ bindings
]

{ #category : 'enumerating' }
DMNInvocation >> children [

	^ { function } , bindings
]

{ #category : 'evaluating' }
DMNInvocation >> evaluateIn: aFEELScope [

	| called |
	called := function valueIn: aFEELScope.
	called feelType isFunction ifFalse: [ FEELFailure signal: function text trimBoth , ' is no function' ].
	^ called
		  valueWithArguments: (bindings collect: [ :each | each valueIn: aFEELScope ])
		  names: (bindings collect: [ :each | each name ])
		  in: aFEELScope run
]

{ #category : 'accessing' }
DMNInvocation >> function [

	^ function
]

{ #category : 'accessing' }
DMNInvocation >> function: aDMNExpression [

	function := self own: aDMNExpression
]

{ #category : 'initialization' }
DMNInvocation >> initialize [

	super initialize.
	bindings := OrderedCollection new
]

{ #category : 'private' }
DMNInvocation >> typeOfParts [

	^ function staticType resultType
]

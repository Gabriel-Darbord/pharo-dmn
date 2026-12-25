"
I am a box that defines a function. A function in Java or PMML is read, and never run.

Instance Variables
	parameters: an Array of DMNContextEntry, for their names and types
	body: a DMNExpression, or nil
	kind: 'FEEL', 'Java' or 'PMML'
"
Class {
	#name : 'DMNFunctionDefinition',
	#superclass : 'DMNExpression',
	#instVars : [
		'parameters',
		'body',
		'kind'
	],
	#category : 'DMN-Expressions',
	#package : 'DMN',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
DMNFunctionDefinition class >> kind [

	^ 'function definition'
]

{ #category : 'accessing' }
DMNFunctionDefinition >> addParameter: aDMNContextEntry [

	(parameters anySatisfy: [ :each | each name = aDMNContextEntry name ]) ifTrue: [
		self refuse: 'There are two parameters ' , aDMNContextEntry name ].
	^ parameters add: (self own: aDMNContextEntry)
]

{ #category : 'accessing' }
DMNFunctionDefinition >> body [

	^ body
]

{ #category : 'accessing' }
DMNFunctionDefinition >> body: aDMNExpression [

	body := self own: aDMNExpression
]

{ #category : 'enumerating' }
DMNFunctionDefinition >> children [

	^ body ifNil: [ parameters ] ifNotNil: [ parameters copyWith: body ]
]

{ #category : 'compiling' }
DMNFunctionDefinition >> compilePartsWith: aDMNCompiler names: aFEELNames [

	| types |
	parameters do: [ :each | each compileWith: aDMNCompiler names: aFEELNames ].
	self isExternal ifTrue: [ ^ self ].
	types := Dictionary new.
	parameters do: [ :each | types at: each name put: each type ].
	body ifNotNil: [ body compileWith: aDMNCompiler names: (aFEELNames inner: types) ]
]

{ #category : 'private' }
DMNFunctionDefinition >> convert: aValue in: aFEELRun [
	"The type is about the result of the function, or says no more than my parameters do."

	^ aValue
]

{ #category : 'evaluating' }
DMNFunctionDefinition >> evaluateIn: aFEELScope [

	^ self functionNamed: name in: aFEELScope
]

{ #category : 'evaluating' }
DMNFunctionDefinition >> functionNamed: aName in: aFEELScope [

	self isExternal ifTrue: [ FEELFailure signal: ('A function in {1} is not run' format: { kind }) ].
	body ifNil: [ FEELFailure signal: 'The function has no body' ].
	^ (FEELClosure new
		   setName: aName
		   parameters: self parameterNames
		   types: self parameterTypes
		   resultType: (self type isFunction
				    ifTrue: [ type resultType ]
				    ifFalse: [ self type ])) setBody: body scope: aFEELScope
]

{ #category : 'initialization' }
DMNFunctionDefinition >> initialize [

	super initialize.
	kind := 'FEEL'.
	parameters := OrderedCollection new
]

{ #category : 'testing' }
DMNFunctionDefinition >> isExternal [

	^ kind ~= 'FEEL'
]

{ #category : 'accessing' }
DMNFunctionDefinition >> kind [

	^ kind
]

{ #category : 'accessing' }
DMNFunctionDefinition >> kind: aString [

	kind := aString
]

{ #category : 'accessing' }
DMNFunctionDefinition >> parameterNames [

	^ parameters collect: [ :each | each name ] as: Array
]

{ #category : 'accessing' }
DMNFunctionDefinition >> parameterTypes [

	^ parameters collect: [ :each | each type ] as: Array
]

{ #category : 'accessing' }
DMNFunctionDefinition >> parameters [

	^ parameters
]

{ #category : 'accessing' }
DMNFunctionDefinition >> resultType [
	"The model may give me the type of the function or the type of its result."

	self type isFunction ifTrue: [ ^ type resultType ].
	^ (self type isAny and: [ body isNotNil and: [ self isExternal not ] ])
		  ifTrue: [ body staticType ]
		  ifFalse: [ self type ]
]

{ #category : 'accessing' }
DMNFunctionDefinition >> staticType [

	^ FEELType functionFrom: self parameterTypes to: self resultType
]

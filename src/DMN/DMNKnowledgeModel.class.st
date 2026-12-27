"
I am a business knowledge model: a function with a name that decisions share.

Instance Variables
	function: a DMNFunctionDefinition
"
Class {
	#name : 'DMNKnowledgeModel',
	#superclass : 'DMNNode',
	#instVars : [
		'function'
	],
	#category : 'DMN-Model',
	#package : 'DMN',
	#tag : 'Model'
}

{ #category : 'accessing' }
DMNKnowledgeModel class >> kind [

	^ 'business knowledge model'
]

{ #category : 'private' }
DMNKnowledgeModel >> addTo: aDMNNode [

	(aDMNNode knowledge includes: self) ifFalse: [ aDMNNode knowledge add: self ]
]

{ #category : 'evaluating' }
DMNKnowledgeModel >> call: someValues in: aDMNRun [

	| closure |
	closure := function functionNamed: name in: (self scopeIn: aDMNRun).
	^ self resultType coerce: (closure valueWithArguments: someValues in: aDMNRun) in: aDMNRun
]

{ #category : 'enumerating' }
DMNKnowledgeModel >> children [

	^ function ifNil: [ #(  ) ] ifNotNil: [ { function } ]
]

{ #category : 'compiling' }
DMNKnowledgeModel >> compileWith: aDMNCompiler [

	super compileWith: aDMNCompiler.
	function ifNotNil: [ function compileWith: aDMNCompiler names: self names ]
]

{ #category : 'accessing' }
DMNKnowledgeModel >> function [

	^ function
]

{ #category : 'accessing' }
DMNKnowledgeModel >> function: aDMNFunctionDefinition [

	function := self own: aDMNFunctionDefinition.
	self changed
]

{ #category : 'testing' }
DMNKnowledgeModel >> isInformation [

	^ false
]

{ #category : 'compiling' }
DMNKnowledgeModel >> names [
	"My own name is in reach: a function may call itself."

	^ super names
		  at: self variableName put: self staticType;
		  yourself
]

{ #category : 'accessing' }
DMNKnowledgeModel >> resultType [
	"A model may give me the type of the function or the type of its result."

	^ self type isFunction
		  ifTrue: [ type resultType ]
		  ifFalse: [ type ]
]

{ #category : 'running' }
DMNKnowledgeModel >> scopeIn: aDMNRun [

	^ (super scopeIn: aDMNRun)
		  at: self variableName put: (aDMNRun valueOfNode: self);
		  yourself
]

{ #category : 'accessing' }
DMNKnowledgeModel >> staticType [
	"While I am read, or without a function, only this much is known."

	self compile.
	(function isNil or: [ isCompiled not ]) ifTrue: [ ^ FEELType function ].
	^ FEELType functionFrom: function parameterTypes to: (self resultType isAny
			   ifTrue: [ function resultType ]
			   ifFalse: [ self resultType ])
]

{ #category : 'evaluating' }
DMNKnowledgeModel >> valueIn: aDMNRun [

	self compile.
	function ifNil: [
			aDMNRun addProblem: (FEELProblem text: 'The function has no body').
			^ nil ].
	^ (DMNNodeFunction new
		   setName: name
		   parameters: function parameterNames
		   types: function parameterTypes
		   resultType: self staticType resultType) setNode: self run: aDMNRun
]

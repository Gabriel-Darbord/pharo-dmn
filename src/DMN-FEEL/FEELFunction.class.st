"
I am a function: one of FEEL, one written in an expression or in a model, or one of your own, made from a block.

	half := FEELFunction named: 'half' parameters: #( 'value' ) do: [ :value | value / 2 ].
	(FEEL expression: 'half(10)') at: 'half' put: half; value ""5""

A function answers nil and leaves a reason where it signals a FEELFailure.

Instance Variables
	name: a String, or nil for a function without a name
	parameters: the names of the parameters
	types: the FEELType of each parameter
	resultType: the FEELType of the result
"
Class {
	#name : 'FEELFunction',
	#superclass : 'FEELValue',
	#instVars : [
		'name',
		'parameters',
		'types',
		'resultType'
	],
	#category : 'DMN-FEEL-Functions',
	#package : 'DMN-FEEL',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
FEELFunction class >> named: aName parameters: someNames do: aBlock [
	"The block takes one argument for each parameter."

	^ self
		  named: aName
		  parameters: someNames
		  types: (someNames collect: [ :each | FEELType any ])
		  do: aBlock
]

{ #category : 'instance creation' }
FEELFunction class >> named: aName parameters: someNames types: someTypes do: aBlock [
	"An argument that has not the type of its parameter gives null, and the block does not run."

	^ (FEELBlockFunction new
		   setName: aName
		   parameters: someNames asArray
		   types: someTypes asArray
		   resultType: FEELType any) setBlock: aBlock
]

{ #category : 'private' }
FEELFunction >> convert: someValues in: aFEELRun [

	^ someValues collectWithIndex: [ :each :index | (types at: index) coerce: each in: aFEELRun ]
]

{ #category : 'private' }
FEELFunction >> evaluate: someValues in: aFEELRun [
	"The values have the types of my parameters."

	self subclassResponsibility
]

{ #category : 'printing' }
FEELFunction >> feelPrintOn: aStream [

	aStream
		nextPutAll: 'function ';
		nextPutAll: (name ifNil: [ '' ]);
		nextPut: $(;
		nextPutAll: (', ' join: parameters);
		nextPut: $)
]

{ #category : 'accessing' }
FEELFunction >> feelType [

	^ FEELType functionFrom: types to: resultType
]

{ #category : 'accessing' }
FEELFunction >> name [

	^ name
]

{ #category : 'accessing' }
FEELFunction >> parameters [

	^ parameters
]

{ #category : 'initialization' }
FEELFunction >> setName: aName parameters: someNames types: someTypes resultType: aType [

	name := aName.
	parameters := someNames.
	types := someTypes.
	resultType := aType
]

{ #category : 'accessing' }
FEELFunction >> title [
	"How a message to a person names me."

	^ name ifNil: [ 'The function' ] ifNotNil: [ 'The function ' , name ]
]

{ #category : 'accessing' }
FEELFunction >> types [

	^ types
]

{ #category : 'evaluating' }
FEELFunction >> valueWithArguments: someObjects [
	"Call me from Pharo. Signal a FEELFailure where FEEL answers null because of an error."

	| run |
	run := FEELRun new.
	^ self valueWithArguments: (run feelValueOf: someObjects) in: run
]

{ #category : 'evaluating' }
FEELFunction >> valueWithArguments: someValues in: aFEELRun [

	someValues size = parameters size ifFalse: [
			FEELFailure signal: ('{1} takes {2} arguments, not {3}' format: {
						 self title.
						 parameters size.
						 someValues size }) ].
	^ aFEELRun nested: [ self evaluate: (self convert: someValues in: aFEELRun) in: aFEELRun ]
]

{ #category : 'evaluating' }
FEELFunction >> valueWithArguments: someValues names: someNames in: aFEELRun [

	someNames do: [ :each |
			(parameters includes: each) ifFalse: [
					FEELFailure signal: ('{1} has no parameter {2}' format: {
								 self title.
								 each }) ] ].
	^ self
		  valueWithArguments: (parameters collect: [ :each |
					   | index |
					   index := someNames indexOf: each.
					   index = 0 ifTrue: [
							   FEELFailure signal: ('The argument {1} of {2} is missing' format: {
										    each.
										    self title }) ].
					   someValues at: index ])
		  in: aFEELRun
]

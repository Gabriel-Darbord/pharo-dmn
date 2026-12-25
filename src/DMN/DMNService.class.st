"
I am a decision service: some decisions that a caller runs as one function. The parameters are first my input data, then my input decisions, which I do not run.

Instance Variables
	outputs: the DMNDecision whose values I answer. With more than one, I answer a context
	encapsulated: the DMNDecision that I run and do not show
	inputDecisions: the DMNDecision whose values the caller gives
	inputData: the DMNInput whose values the caller gives
	outputReferences, encapsulatedReferences, inputDecisionReferences, inputDataReferences: the texts that point to them
"
Class {
	#name : 'DMNService',
	#superclass : 'DMNNode',
	#instVars : [
		'outputs',
		'encapsulated',
		'inputDecisions',
		'inputData',
		'outputReferences',
		'encapsulatedReferences',
		'inputDecisionReferences',
		'inputDataReferences'
	],
	#category : 'DMN-Model',
	#package : 'DMN',
	#tag : 'Model'
}

{ #category : 'accessing' }
DMNService class >> kind [

	^ 'decision service'
]

{ #category : 'reading' }
DMNService >> addEncapsulatedReference: aString [

	encapsulatedReferences add: aString
]

{ #category : 'reading' }
DMNService >> addInputDataReference: aString [

	inputDataReferences add: aString
]

{ #category : 'reading' }
DMNService >> addInputDecisionReference: aString [

	inputDecisionReferences add: aString
]

{ #category : 'reading' }
DMNService >> addOutputReference: aString [

	outputReferences add: aString
]

{ #category : 'private' }
DMNService >> addTo: aDMNNode [

	(aDMNNode knowledge includes: self) ifFalse: [ aDMNNode knowledge add: self ]
]

{ #category : 'evaluating' }
DMNService >> call: someValues in: aDMNRun [
	"My decisions see the arguments, and nothing of the decisions around me."

	| values |
	values := IdentityDictionary new.
	self parameters with: someValues do: [ :node :value | values at: node put: value ].
	^ self resultType coerce: (aDMNRun withValues: values do: [ self valueOfOutputsIn: aDMNRun ]) in: aDMNRun
]

{ #category : 'private' }
DMNService >> decisionsAt: someReferences [

	^ someReferences collect: [ :each |
			  | node |
			  node := self model nodeAt: each for: self.
			  node isDecision ifFalse: [ self refuse: '{1} is no decision' format: { node title } ].
			  node ]
]

{ #category : 'accessing' }
DMNService >> encapsulated [

	^ encapsulated
]

{ #category : 'initialization' }
DMNService >> initialize [

	super initialize.
	outputs := OrderedCollection new.
	encapsulated := OrderedCollection new.
	inputDecisions := OrderedCollection new.
	inputData := OrderedCollection new.
	outputReferences := OrderedCollection new.
	encapsulatedReferences := OrderedCollection new.
	inputDecisionReferences := OrderedCollection new.
	inputDataReferences := OrderedCollection new
]

{ #category : 'accessing' }
DMNService >> inputData [

	^ inputData
]

{ #category : 'accessing' }
DMNService >> inputDecisions [

	^ inputDecisions
]

{ #category : 'testing' }
DMNService >> isInformation [

	^ false
]

{ #category : 'testing' }
DMNService >> isService [

	^ true
]

{ #category : 'accessing' }
DMNService >> outputs [

	^ outputs
]

{ #category : 'accessing' }
DMNService >> parameterNames [

	^ self parameters collect: [ :each | self qualifiedNameOf: each ] as: Array
]

{ #category : 'accessing' }
DMNService >> parameterTypes [

	^ self parameters collect: [ :each | each type ] as: Array
]

{ #category : 'accessing' }
DMNService >> parameters [
	"The nodes whose values the caller gives."

	^ inputData , inputDecisions
]

{ #category : 'reading' }
DMNService >> resolveReferences [

	super resolveReferences.
	outputs := self decisionsAt: outputReferences.
	encapsulated := self decisionsAt: encapsulatedReferences.
	inputDecisions := self decisionsAt: inputDecisionReferences.
	inputData := inputDataReferences collect: [ :each |
			             | node |
			             node := self model nodeAt: each for: self.
			             node isInput ifFalse: [ self refuse: '{1} is no input data' format: { node title } ].
			             node ]
]

{ #category : 'accessing' }
DMNService >> resultType [
	"A model may give me the type of the function or the type of its result."

	^ self type isFunction
		  ifTrue: [ type resultType ]
		  ifFalse: [ type ]
]

{ #category : 'accessing' }
DMNService >> staticType [

	self compile.
	^ FEELType functionFrom: self parameterTypes to: (self resultType isAny
			   ifTrue: [ self typeOfOutputs ]
			   ifFalse: [ self resultType ])
]

{ #category : 'private' }
DMNService >> typeOfOutputs [
	"A decision of mine may call me, so I look only at the types that the model declares."

	^ outputs size = 1
		  ifTrue: [ outputs first type ]
		  ifFalse: [ FEELType contextOf: (self typesOf: outputs) associations ]
]

{ #category : 'evaluating' }
DMNService >> valueIn: aDMNRun [

	self compile.
	^ (DMNNodeFunction new
		   setName: name
		   parameters: self parameterNames
		   types: self parameterTypes
		   resultType: self staticType resultType) setNode: self run: aDMNRun
]

{ #category : 'private' }
DMNService >> valueOfOutputsIn: aDMNRun [
	"With more than one decision I answer a context."

	^ outputs size = 1
		  ifTrue: [ aDMNRun valueOfNode: outputs first ]
		  ifFalse: [ self namesOf: outputs with: [ :each | aDMNRun valueOfNode: each ] ]
]

"
I am a function of the standard. I may have more than one list of parameters, and I take the first one that fits the arguments.

	FEELLibrary functionNamed: 'substring'

Instance Variables
	signatures: an Array of FEELSignature
"
Class {
	#name : 'FEELBuiltin',
	#superclass : 'FEELFunction',
	#instVars : [
		'signatures'
	],
	#category : 'DMN-FEEL-Functions',
	#package : 'DMN-FEEL',
	#tag : 'Functions'
}

{ #category : 'accessing' }
FEELBuiltin >> feelType [

	^ FEELOverloadedType new
		  setChoices: (signatures collect: [ :each | FEELType functionFrom: each types to: each resultType ]);
		  yourself
]

{ #category : 'initialization' }
FEELBuiltin >> setSignatures: someSignatures [

	signatures := someSignatures
]

{ #category : 'accessing' }
FEELBuiltin >> signatures [

	^ signatures
]

{ #category : 'private' }
FEELBuiltin >> try: someSignatures converting: aBlock in: aFEELRun [
	"Take the first signature that fits. When none does, the failure of the last one is the reason."

	someSignatures ifEmpty: [ FEELFailure signal: self title , ' has other parameters' ].
	someSignatures doWithIndex: [ :signature :index |
			| arguments |
			arguments := [ aBlock value: signature ]
				             on: FEELFailure
				             do: [ :failure | index = someSignatures size ifTrue: [ failure pass ] ].
			arguments ifNotNil: [
				^ aFEELRun nested: [ (aFEELRun library perform: signature selector withArguments: arguments asArray) asFEELValue ] ] ]
]

{ #category : 'evaluating' }
FEELBuiltin >> valueWithArguments: someValues in: aFEELRun [

	^ self
		  try: (signatures select: [ :each | each acceptsCount: someValues size ])
		  converting: [ :signature | signature argumentsFor: someValues ]
		  in: aFEELRun
]

{ #category : 'evaluating' }
FEELBuiltin >> valueWithArguments: someValues names: someNames in: aFEELRun [

	^ self
		  try: (signatures select: [ :each | each acceptsNames: someNames ])
		  converting: [ :signature | signature convertNamed: someValues names: someNames ]
		  in: aFEELRun
]

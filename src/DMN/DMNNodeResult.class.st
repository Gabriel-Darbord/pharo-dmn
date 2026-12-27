"
I tell why a run gave a node of the model its value: what its tables did, what went wrong, and the results of the nodes that it needs.

	run := model runWith: { 'Age' -> 12 }.
	run valueOf: 'Price'.
	(run resultOf: 'Price') explanation

The explanation is a text such as this:

	Price is 5
		the table gives 5
			Ticket is ""reduced""
			rule 1 matches, and is taken: ""reduced"" -> yes
			rule 2: ""full"" -> no
		Ticket is ""reduced""
			Age is 12

I run nothing. A node that the run did not need has no value.

Instance Variables
	node: a DMNNode
	run: a DMNRun
"
Class {
	#name : 'DMNNodeResult',
	#superclass : 'Object',
	#instVars : [
		'node',
		'run'
	],
	#category : 'DMN-Running',
	#package : 'DMN',
	#tag : 'Running'
}

{ #category : 'printing' }
DMNNodeResult >> explainOn: aStream indent: anInteger told: nodes [

	aStream
		tab: anInteger;
		<< self name;
		<< ' is '.
	aStream << (node isInformation
		 ifTrue: [ self valueText ]
		 ifFalse: [ 'a ' , node kind ]).
	(nodes includes: node) ifTrue: [ ^ self ].
	nodes add: node.
	self tables do: [ :each |
			aStream cr.
			each explainOn: aStream indent: anInteger + 1 ].
	self problems do: [ :each |
			aStream
				cr;
				tab: anInteger + 1;
				<< 'problem: '.
			aStream print: each ].
	self requirements do: [ :each |
			aStream cr.
			each explainOn: aStream indent: anInteger + 1 told: nodes ]
]

{ #category : 'printing' }
DMNNodeResult >> explanation [
	"Answer a text that tells how my value came out. A node that several others need is told once."

	^ String streamContents: [ :stream | self explainOn: stream indent: 0 told: IdentitySet new ]
]

{ #category : 'testing' }
DMNNodeResult >> hasValue [
	"Say whether the run needed me. My value can be nil all the same."

	^ run hasValueOf: node
]

{ #category : 'accessing' }
DMNNodeResult >> name [

	^ node name
]

{ #category : 'accessing' }
DMNNodeResult >> node [

	^ node
]

{ #category : 'printing' }
DMNNodeResult >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self name;
		nextPutAll: ' is ';
		nextPutAll: self valueText;
		nextPut: $)
]

{ #category : 'accessing' }
DMNNodeResult >> problems [

	^ run problems select: [ :each | each place isNotNil and: [ each place node == node ] ]
]

{ #category : 'accessing' }
DMNNodeResult >> requirements [
	"The results of the nodes that I require."

	^ node requirements collect: [ :each | run resultOfNode: each ]
]

{ #category : 'accessing' }
DMNNodeResult >> run [

	^ run
]

{ #category : 'initialization' }
DMNNodeResult >> setNode: aDMNNode run: aDMNRun [

	node := aDMNNode.
	run := aDMNRun
]

{ #category : 'accessing' }
DMNNodeResult >> tables [
	"Answer a DMNTableResult for each time that a table of mine ran."

	^ run tables select: [ :each | each node == node ]
]

{ #category : 'accessing' }
DMNNodeResult >> value [

	^ self hasValue ifTrue: [ run valueOfNode: node ]
]

{ #category : 'accessing' }
DMNNodeResult >> valueText [

	^ self hasValue
		  ifTrue: [ FEELType shortTextOf: self value ]
		  ifFalse: [ 'not needed' ]
]

"
I draw the graph of the decisions of a model as the standard does. A decision is a box, input data are a box with round ends, and a function is a box with cut corners. An arrow goes from what is needed to what needs it: a full line for a value, a dashed one for a function.

	(DMNGraph of: model) canvas open.
	(DMNGraph ofRun: run) canvas open

The graph of a run shows the value of each node. A node that the run did not need is pale. The model of each shape is a DMNNodeResult or a DMNNode, so that a click in an inspector opens it.

Instance Variables
	canvas: an RSCanvas
	shapes: a Dictionary from DMNNode to its shape
"
Class {
	#name : 'DMNGraph',
	#superclass : 'Object',
	#instVars : [
		'canvas',
		'shapes'
	],
	#category : 'DMN-Inspector',
	#package : 'DMN-Inspector'
}

{ #category : 'instance creation' }
DMNGraph class >> of: aDMNModel [
	"Draw the model without values."

	^ self new
		  drawNodes: aDMNModel nodes with: [ :node | node ] text: [ :node | node typeName ifNil: [ '' ] ];
		  yourself
]

{ #category : 'instance creation' }
DMNGraph class >> ofRun: aDMNRun [
	"Draw the model with the values of the run."

	^ self new
		  drawNodes: aDMNRun model nodes with: [ :node | aDMNRun resultOfNode: node ] text: [ :result | result graphText ];
		  yourself
]

{ #category : 'private' }
DMNGraph >> allNodesFrom: someNodes [
	"The nodes, and those of other models that they need."

	| found index |
	found := OrderedCollection withAll: someNodes.
	index := 1.
	[ index <= found size ] whileTrue: [
			(found at: index) graphNeeds do: [ :each | (found includes: each) ifFalse: [ found add: each ] ].
			index := index + 1 ].
	^ found
]

{ #category : 'private' }
DMNGraph >> arrange [
	"The decisions that nobody needs stand at the top, and the inputs at the bottom, against the arrows."

	RSSugiyamaLayout new
		horizontalGap: 30;
		verticalGap: 60;
		on: canvas nodes edges: (canvas lines collect: [ :each |
						 RSLine new
							 from: each to;
							 to: each from;
							 yourself ])
]

{ #category : 'accessing' }
DMNGraph >> canvas [

	^ canvas
]

{ #category : 'drawing' }
DMNGraph >> drawArrowFrom: aDMNNode to: anotherDMNNode [

	| line |
	line := RSArrowedLine new
		        from: (shapes at: aDMNNode);
		        to: (shapes at: anotherDMNNode);
		        color: Color gray;
		        withBorderAttachPoint;
		        yourself.
	aDMNNode isInformation ifFalse: [ line dashed ].
	canvas add: line
]

{ #category : 'drawing' }
DMNGraph >> drawNodes: someNodes with: aBlock text: anotherBlock [
	"The first block answers the object behind the shape of a node, the second one the text below its name."

	(self allNodesFrom: someNodes) do: [ :node |
			| model |
			model := aBlock value: node.
			shapes at: node put: (self shapeFor: node model: model text: (anotherBlock value: model)) ].
	canvas addAll: shapes values.
	shapes keysDo: [ :node | node graphNeeds do: [ :each | self drawArrowFrom: each to: node ] ].
	self arrange.
	canvas @ RSCanvasController
]

{ #category : 'initialization' }
DMNGraph >> initialize [

	super initialize.
	canvas := RSCanvas new.
	shapes := OrderedDictionary new
]

{ #category : 'private' }
DMNGraph >> labelFor: aString [

	^ RSLabel new
		  text: (aString truncateWithElipsisTo: 40);
		  color: Color black;
		  yourself
]

{ #category : 'private' }
DMNGraph >> shapeFor: aDMNNode model: anObject text: aString [

	| name value box |
	name := (self labelFor: aDMNNode name) bold.
	value := self labelFor: aString.
	aString isEmpty ifFalse: [
			name position: 0 @ -10.
			value position: 0 @ 10 ].
	box := aDMNNode graphShapeOf: (name width max: value width) + 30 @ 48.
	box
		color: (aDMNNode graphColor alpha: (anObject isPale
						  ifTrue: [ 0.35 ]
						  ifFalse: [ 1 ]));
		withBorder.
	^ RSComposite new
		  shapes: {
				  box.
				  name.
				  value };
		  model: anObject;
		  yourself
]

{ #category : 'accessing' }
DMNGraph >> shapes [
	"A dictionary from each DMNNode to its shape."

	^ shapes
]

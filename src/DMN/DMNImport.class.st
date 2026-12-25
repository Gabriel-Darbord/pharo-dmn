"
I am another model that a model uses. My name stands before the names of its elements, as in Prices.Discount. With an empty name, its elements are in reach by their own names.

Instance Variables
	namespace: the namespace of the other model
	location: where the file says that the other model is, or nil
	importedModel: the DMNModel, once it is read
"
Class {
	#name : 'DMNImport',
	#superclass : 'DMNElement',
	#instVars : [
		'namespace',
		'location',
		'importedModel'
	],
	#category : 'DMN-Model',
	#package : 'DMN',
	#tag : 'Model'
}

{ #category : 'accessing' }
DMNImport class >> kind [

	^ 'import'
]

{ #category : 'accessing' }
DMNImport >> importedModel [

	^ importedModel
]

{ #category : 'accessing' }
DMNImport >> importedModel: aDMNModel [

	importedModel := aDMNModel
]

{ #category : 'accessing' }
DMNImport >> localNameOf: aName [
	"Answer the name of an element inside of my model, or nil when the name does not start with mine."

	name isEmpty ifTrue: [ ^ aName ].
	^ ((aName beginsWith: name) and: [ aName size > (name size + 1) and: [ (aName at: name size + 1) = $. ] ]) ifTrue: [
		  aName allButFirst: name size + 1 ]
]

{ #category : 'accessing' }
DMNImport >> location [

	^ location
]

{ #category : 'accessing' }
DMNImport >> location: aString [

	location := aString
]

{ #category : 'accessing' }
DMNImport >> namespace [

	^ namespace
]

{ #category : 'accessing' }
DMNImport >> namespace: aString [

	namespace := aString
]

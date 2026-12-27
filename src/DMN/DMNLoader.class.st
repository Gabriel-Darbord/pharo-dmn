"
I read a model and the models that it imports. I look for an import in the texts that I was given, and among the files that end with .dmn in the folder of the model. I never leave this folder, and I never use the network.

	DMNLoader new
		addText: importedText;
		modelFrom: text

Instance Variables
	folder: a FileReference, or nil when there is none or when I have read its files
	models: a Dictionary from a namespace to the DMNModel that is read
	texts: a Dictionary from a namespace to the text of a model
"
Class {
	#name : 'DMNLoader',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'models',
		'texts'
	],
	#category : 'DMN-Reading',
	#package : 'DMN',
	#tag : 'Reading'
}

{ #category : 'imports' }
DMNLoader >> add: aDMNModel [
	"The reader starts with the model. From now on others can import it."

	models at: aDMNModel namespace put: aDMNModel
]

{ #category : 'adding' }
DMNLoader >> addText: aString [
	"Let the models that I read import this one."

	texts at: (DMNReader new headFrom: aString) namespace put: aString
]

{ #category : 'private' }
DMNLoader >> encodingOf: aByteArray [

	| start index |
	(#( #[ 254 255 ] #[ 255 254 ] ) anySatisfy: [ :mark | aByteArray beginsWith: mark ]) ifTrue: [ ^ 'utf-16' ].
	start := (aByteArray first: (200 min: aByteArray size)) asString.
	index := start findString: 'encoding='.
	index = 0 ifTrue: [ ^ 'utf-8' ].
	start := start allButFirst: index + 8.
	^ start isEmpty
		  ifTrue: [ 'utf-8' ]
		  ifFalse: [ start allButFirst copyUpTo: start first ]
]

{ #category : 'initialization' }
DMNLoader >> initialize [

	super initialize.
	models := Dictionary new.
	texts := Dictionary new
]

{ #category : 'imports' }
DMNLoader >> modelFor: aDMNImport [
	"Answer the model that is imported. Read it when that did not happen yet."

	^ models at: aDMNImport namespace ifAbsent: [ self readModelFrom: (self textFor: aDMNImport) ]
]

{ #category : 'reading' }
DMNLoader >> modelFrom: aString [
	"The elements look for each other when all models are read: two models may import each other. The expressions are read last, so that a type that is missing refuses the model."

	| model |
	model := self readModelFrom: aString.
	models do: [ :each | each resolveReferences ].
	models do: [ :each | each compile ].
	^ model
]

{ #category : 'reading' }
DMNLoader >> modelFromFile: aFileReference [

	folder := aFileReference asFileReference parent.
	^ self modelFrom: (self textOf: aFileReference asFileReference)
]

{ #category : 'private' }
DMNLoader >> readFolder [
	"Look at the files next to the first model, and nowhere else. A location in a model may name any file or address, so I do not follow it. A file that is no model is none of my business."

	folder ifNil: [ ^ self ].
	folder files select: [ :each | each extension = 'dmn' ] thenDo: [ :each |
			[ self addText: (self textOf: each) ]
				on: DMNError
				do: [ nil ] ].
	folder := nil
]

{ #category : 'private' }
DMNLoader >> readModelFrom: aString [

	^ DMNReader new
		  loader: self;
		  modelFrom: aString
]

{ #category : 'private' }
DMNLoader >> textFor: aDMNImport [

	^ texts at: aDMNImport namespace ifAbsent: [
			  self readFolder.
			  texts
				  at: aDMNImport namespace
				  ifAbsent: [ aDMNImport refuse: 'I do not find the model with the namespace ' , aDMNImport namespace ] ]
]

{ #category : 'private' }
DMNLoader >> textOf: aFileReference [
	"The first line of XML names the encoding. Without a name it is UTF-8."

	| bytes encoder |
	aFileReference size > DMNReader maximumSize ifTrue: [ DMNError signal: 'The file is too large' ].
	bytes := aFileReference binaryReadStreamDo: [ :stream | stream upToEnd ].
	encoder := ZnCharacterEncoder newForEncoding: (self encodingOf: bytes).
	^ [ (encoder decodeBytes: bytes) copyWithout: (Character value: 16rFEFF) ]
		  on: ZnCharacterEncodingError
		  do: [ :error |
				  DMNError signal: ('The file is no text in {1}: {2}' format: {
							   encoder identifier.
							   error messageText }) ]
]

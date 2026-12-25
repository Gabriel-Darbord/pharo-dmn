"
I am one file with tests of the official kit. I know the model that my cases run.

	(DMNKit new fileNamed: '0001-input-data-string-test-01') cases first problem. ""nil""

Instance Variables
	file: a FileReference
	kit: a DMNKit
	xml: the root element of the file, or nil
	model: the DMNModel, or nil when nobody read it yet
"
Class {
	#name : 'DMNKitFile',
	#superclass : 'Object',
	#instVars : [
		'file',
		'kit',
		'xml',
		'model'
	],
	#category : 'DMN-Tests-Kit',
	#package : 'DMN-Tests',
	#tag : 'Kit'
}

{ #category : 'accessing' }
DMNKitFile >> cases [

	^ self xml elements select: [ :each | each localName = 'testCase' ] thenCollect: [ :each |
			  DMNKitCase new
				  setFile: self xml: each;
				  yourself ]
]

{ #category : 'accessing' }
DMNKitFile >> folderName [
	"The compliance level and the folder, as the kit writes them in a report."

	^ '/' join: {
			  file parent parent basename.
			  file parent basename }
]

{ #category : 'accessing' }
DMNKitFile >> kit [

	^ kit
]

{ #category : 'accessing' }
DMNKitFile >> level [

	^ file parent parent basename
]

{ #category : 'accessing' }
DMNKitFile >> model [

	^ model ifNil: [ model := DMNModel fromFile: self modelFile ]
]

{ #category : 'private' }
DMNKitFile >> modelFile [
	"Some files do not name their model: then it is the only one of the folder."

	^ self xml elements
		  detect: [ :each | each localName = 'modelName' ]
		  ifFound: [ :each | file parent / each contentString trimBoth ]
		  ifNone: [ (file parent filesMatching: '*.dmn') first ]
]

{ #category : 'accessing' }
DMNKitFile >> name [

	^ file basenameWithoutExtension
]

{ #category : 'printing' }
DMNKitFile >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << self name << ')'
]

{ #category : 'initialization' }
DMNKitFile >> setFile: aFileReference kit: aDMNKit [

	file := aFileReference.
	kit := aDMNKit
]

{ #category : 'accessing' }
DMNKitFile >> xml [

	^ xml ifNil: [ xml := (XMLDOMParser parse: (file readStreamDo: [ :stream | stream upToEnd ])) root ]
]

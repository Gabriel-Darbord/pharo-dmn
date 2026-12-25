"
I am the official set of tests of DMN, the ""Technology Compatibility Kit"". The folder `tck` of the repository holds a copy, which the script `scripts/update-kit.sh` makes.

	DMNKit new cases size.
	(DMNKit new caseNamed: '0001-input-data-string-test-01/001') problem. ""nil""

`exceptions` lists the cases that do not pass, each with its reason.

Instance Variables
	directory: a FileReference to the copy
	files: the DMNKitFile of each file with tests, or nil when nobody read them yet
"
Class {
	#name : 'DMNKit',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'files'
	],
	#category : 'DMN-Tests-Kit',
	#package : 'DMN-Tests',
	#tag : 'Kit'
}

{ #category : 'accessing' }
DMNKit >> caseNamed: aPath [
	"The path is the name of a file, a slash, and the id of a case."

	^ (self fileNamed: (aPath copyUpToLast: $/)) cases detect: [ :each | each path = aPath ]
]

{ #category : 'accessing' }
DMNKit >> cases [

	^ self files flatCollect: [ :each | each cases ]
]

{ #category : 'accessing' }
DMNKit >> compliantCases [
	"The cases that count for a report. The folder `non-compliant` holds others that the authors of the kit set aside."

	^ (self files select: [ :each | each level beginsWith: 'compliance' ]) flatCollect: [ :each | each cases ]
]

{ #category : 'accessing' }
DMNKit >> exceptions [
	"Answer a dictionary from the path of each case that does not pass to the reason."

	| reason exceptions |
	reason := 'It calls a method of Java. A model may name any method, so this library reads such a function and never runs it.'.
	exceptions := Dictionary new.
	#( 'boxed_001' 'literal_001' 'literal_002' 'literal_005' 'literal_006' 'literal_007' 'literal_010' 'literal_011' 'literal_012'
	   'varargs_001' ) do: [ :each | exceptions at: '0076-feel-external-java-test-01/' , each put: reason ].
	^ exceptions
]

{ #category : 'accessing' }
DMNKit >> fileNamed: aName [

	^ self files detect: [ :each | each name = aName ]
]

{ #category : 'accessing' }
DMNKit >> files [

	^ files ifNil: [
			  files := ((directory allFiles select: [ :each | each extension = 'xml' ]) sorted: [ :each | each fullName ] ascending)
				           collect: [ :each |
						           DMNKitFile new
							           setFile: each kit: self;
							           yourself ] ]
]

{ #category : 'initialization' }
DMNKit >> initialize [

	super initialize.
	directory := DMNRepository directory / 'tck'
]

{ #category : 'reporting' }
DMNKit >> writeResultsOn: aStream [

	self compliantCases do: [ :each |
			| problem |
			problem := each problem.
			aStream << ('"{1}","{2}","{3}","{4}","{5}"' format: {
					 each file folderName.
					 each file name.
					 each id.
					 (problem ifNil: [ 'SUCCESS' ] ifNotNil: [ 'ERROR' ]).
					 (problem ifNil: [ '' ] ifNotNil: [ problem copyReplaceAll: '"' with: '""' ]) }).
			aStream lf ]
]

{ #category : 'reporting' }
DMNKit >> writeResultsTo: aFileReference [
	"Run the cases of the levels 2 and 3, and write the file that the kit keeps for each engine, under the name tck_results.csv."

	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :stream | self writeResultsOn: stream ]
]

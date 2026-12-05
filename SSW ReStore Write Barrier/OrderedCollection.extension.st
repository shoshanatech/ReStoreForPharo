Extension { #name : 'OrderedCollection' }

{ #category : '*SSW ReStore Write Barrier' }
OrderedCollection >> isDBImmutable: aBoolean proxy: aDBProxy [

	super isDBImmutable: aBoolean proxy: aDBProxy.
	array
		isImmutable: aBoolean;
		dbImmutabilityHandler: aDBProxy
]

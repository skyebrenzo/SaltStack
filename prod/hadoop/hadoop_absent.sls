
hadoop_nn_absent:
  process.absent:
    - name: NameNode

hadoop_rm_absent:
  process.absent:
    - name: ResourceManager

hadoop_hm_absent:
  process.absent:
    - name: HMaster

hadoop_nm_absent:
  process.absent:
    - name: NodeManager

hadoop_dn_absent:
  process.absent:
    - name: DataNode

hadoop_rs_absent:
  process.absent:
    - name: HRegionServer

